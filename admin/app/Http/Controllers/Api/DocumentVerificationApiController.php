<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Document;
use App\Models\DocumentHistory;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\User;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Carbon;

class DocumentVerificationApiController extends Controller
{
    /**
     * Get document verification dashboard statistics
     */
    public function stats()
    {
        $today = Carbon::today();
        $thirtyDays = Carbon::today()->addDays(30);

        $pendingCount = Document::whereIn('status', ['pending', 'under_review', 'resubmitted'])->count();
        $approvedCount = Document::where('status', 'approved')->count();
        $rejectedCount = Document::where('status', 'rejected')->count();
        $reuploadCount = Document::where('status', 'reupload_requested')->count();
        $expiringCount = Document::whereNotNull('expiry_date')
            ->whereBetween('expiry_date', [$today, $thirtyDays])
            ->count();
        $todaysUploadsCount = Document::whereDate('created_at', $today)->count();
        $totalCount = Document::count();

        return response()->json([
            'status' => 'success',
            'data' => [
                'pending' => $pendingCount,
                'approved' => $approvedCount,
                'rejected' => $rejectedCount,
                'reupload_requested' => $reuploadCount,
                'expiring' => $expiringCount,
                'todays_uploads' => $todaysUploadsCount,
                'total' => $totalCount,
            ]
        ], 200);
    }

    /**
     * Paginated list of documents with comprehensive search and filtering
     */
    public function index(Request $request)
    {
        $query = Document::with(['documentable', 'verifier', 'histories']);

        // Filter by user type (restaurant / delivery_partner)
        if ($request->has('user_type') && $request->user_type != 'all') {
            if ($request->user_type == 'restaurant') {
                $query->where('documentable_type', Restaurant::class);
            } elseif (in_array($request->user_type, ['delivery_partner', 'rider'])) {
                $query->where('documentable_type', DeliveryPartner::class);
            }
        }

        // Filter by verification status
        if ($request->has('status') && $request->status != 'all') {
            $query->where('status', $request->status);
        }

        // Filter by document type
        if ($request->has('document_type') && !empty($request->document_type)) {
            $query->where('document_type', $request->document_type);
        }

        // Search by keyword across user name, phone, email, document number
        if ($request->has('search') && !empty($request->search)) {
            $search = $request->search;
            $query->where(function($q) use ($search) {
                $q->where('document_number', 'LIKE', "%{$search}%")
                  ->orWhere('document_type', 'LIKE', "%{$search}%")
                  ->orWhereHasMorph('documentable', [Restaurant::class, DeliveryPartner::class], function($mq, $type) use ($search) {
                      if ($type === Restaurant::class) {
                          $mq->where('name', 'LIKE', "%{$search}%")
                             ->orWhere('owner_name', 'LIKE', "%{$search}%")
                             ->orWhere('owner_phone', 'LIKE', "%{$search}%")
                             ->orWhere('owner_email', 'LIKE', "%{$search}%");
                      } else {
                          $mq->where('name', 'LIKE', "%{$search}%")
                             ->orWhere('phone', 'LIKE', "%{$search}%")
                             ->orWhere('email', 'LIKE', "%{$search}%");
                      }
                  });
            });
        }

        // Date range filtering
        if ($request->has('date_from') && !empty($request->date_from)) {
            $query->whereDate('created_at', '>=', $request->date_from);
        }
        if ($request->has('date_to') && !empty($request->date_to)) {
            $query->whereDate('created_at', '<=', $request->date_to);
        }

        $documents = $query->orderBy('created_at', 'desc')->paginate($request->get('per_page', 15));

        return response()->json([
            'status' => 'success',
            'data' => $documents
        ], 200);
    }

    /**
     * Get pending documents queue
     */
    public function pending(Request $request)
    {
        $request->merge(['status' => 'pending']);
        return $this->index($request);
    }

    /**
     * Document details by ID
     */
    public function show($id)
    {
        $document = Document::with(['documentable', 'verifier', 'histories'])->findOrFail($id);

        return response()->json([
            'status' => 'success',
            'data' => $document
        ], 200);
    }

    /**
     * Upload a new document or re-submit existing document with history tracking
     */
    public function upload(Request $request)
    {
        $request->validate([
            'documentable_type' => 'required|string', // 'restaurant' or 'delivery_partner'
            'documentable_id' => 'required|integer',
            'document_type' => 'required|string|max:100',
            'document_file' => 'required|file|mimes:jpeg,jpg,png,pdf|max:10240', // Max 10MB
            'document_number' => 'nullable|string|max:100',
            'expiry_date' => 'nullable|date',
        ]);

        $morphClass = $request->documentable_type == 'restaurant' ? Restaurant::class : DeliveryPartner::class;
        $entity = $morphClass::findOrFail($request->documentable_id);

        // File upload storage
        $file = $request->file('document_file');
        $fileName = time() . '_' . preg_replace('/[^a-zA-Z0-9._-]/', '', $file->getClientOriginalName());
        $filePath = $file->storeAs('documents/' . strtolower(class_basename($morphClass)), $fileName, 'public');
        $fileUrl = asset('storage/' . $filePath);

        // Check if document of this type already exists for this entity
        $existingDocument = Document::where('documentable_type', $morphClass)
            ->where('documentable_id', $entity->id)
            ->where('document_type', $request->document_type)
            ->first();

        DB::beginTransaction();
        try {
            if ($existingDocument) {
                $oldPath = $existingDocument->file_path;
                $action = ($existingDocument->status == 'rejected' || $existingDocument->status == 'reupload_requested') ? 'resubmitted' : 'uploaded';

                // Save old version to Audit History
                DocumentHistory::create([
                    'document_id' => $existingDocument->id,
                    'old_file_path' => $oldPath,
                    'new_file_path' => $fileUrl,
                    'status' => 'resubmitted',
                    'action' => $action,
                    'remarks' => 'User re-uploaded document file',
                    'action_by_type' => class_basename($morphClass),
                    'action_by_id' => $entity->id,
                ]);

                // Update document record
                $existingDocument->update([
                    'document_number' => $request->document_number ?? $existingDocument->document_number,
                    'file_path' => $fileUrl,
                    'file_name' => $file->getClientOriginalName(),
                    'mime_type' => $file->getClientMimeType(),
                    'file_size' => $file->getSize(),
                    'status' => 'resubmitted',
                    'rejection_reason' => null,
                    'expiry_date' => $request->expiry_date ?? $existingDocument->expiry_date,
                    'verified_by' => null,
                    'verified_at' => null,
                ]);

                $document = $existingDocument;
            } else {
                // Create new document record
                $document = Document::create([
                    'documentable_type' => $morphClass,
                    'documentable_id' => $entity->id,
                    'document_type' => $request->document_type,
                    'document_number' => $request->document_number,
                    'file_path' => $fileUrl,
                    'file_name' => $file->getClientOriginalName(),
                    'mime_type' => $file->getClientMimeType(),
                    'file_size' => $file->getSize(),
                    'status' => 'pending',
                    'expiry_date' => $request->expiry_date,
                ]);

                // Initial history log
                DocumentHistory::create([
                    'document_id' => $document->id,
                    'old_file_path' => null,
                    'new_file_path' => $fileUrl,
                    'status' => 'pending',
                    'action' => 'uploaded',
                    'remarks' => 'First document upload by user',
                    'action_by_type' => class_basename($morphClass),
                    'action_by_id' => $entity->id,
                ]);
            }

            // Create notification for Admin
            Notification::create([
                'title' => 'New Document Uploaded',
                'message' => "New {$request->document_type} uploaded by " . ($entity->name ?? 'User') . " for verification.",
                'target_audience' => 'admins',
                'status' => 'sent',
                'created_by' => 'System'
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Document uploaded successfully and queued for admin verification.',
                'data' => $document->load('histories')
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Failed to upload document: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Approve document
     */
    public function approve(Request $request, $id)
    {
        $document = Document::with('documentable')->findOrFail($id);
        $adminId = auth()->id() ?? 1;

        DB::beginTransaction();
        try {
            $oldStatus = $document->status;
            $document->status = 'approved';
            $document->rejection_reason = null;
            $document->verified_by = $adminId;
            $document->verified_at = now();
            $document->save();

            // Record in audit log
            DocumentHistory::create([
                'document_id' => $document->id,
                'old_file_path' => $document->file_path,
                'new_file_path' => $document->file_path,
                'status' => 'approved',
                'action' => 'approved',
                'remarks' => $request->remarks ?? 'Document approved by Admin.',
                'action_by_type' => 'Admin',
                'action_by_id' => $adminId,
            ]);

            // Notify User / Partner App
            Notification::create([
                'title' => 'Document Approved! ✓',
                'message' => "Your document '{$document->document_type}' has been verified and approved.",
                'target_audience' => strtolower(class_basename($document->documentable_type)),
                'status' => 'sent',
                'created_by' => 'Admin'
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Document status updated to Approved.',
                'data' => $document->fresh(['verifier', 'histories'])
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Approval failed: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Reject document with reason
     */
    public function reject(Request $request, $id)
    {
        $request->validate([
            'reason' => 'required|string|max:500'
        ]);

        $document = Document::with('documentable')->findOrFail($id);
        $adminId = auth()->id() ?? 1;

        DB::beginTransaction();
        try {
            $document->status = 'rejected';
            $document->rejection_reason = $request->reason;
            $document->verified_by = $adminId;
            $document->verified_at = now();
            $document->save();

            // Audit history
            DocumentHistory::create([
                'document_id' => $document->id,
                'old_file_path' => $document->file_path,
                'new_file_path' => $document->file_path,
                'status' => 'rejected',
                'action' => 'rejected',
                'remarks' => $request->reason,
                'action_by_type' => 'Admin',
                'action_by_id' => $adminId,
            ]);

            // Notify User
            Notification::create([
                'title' => 'Document Verification Failed',
                'message' => "Your document '{$document->document_type}' was rejected. Reason: {$request->reason}",
                'target_audience' => strtolower(class_basename($document->documentable_type)),
                'status' => 'sent',
                'created_by' => 'Admin'
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Document rejected successfully.',
                'data' => $document->fresh(['verifier', 'histories'])
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Rejection failed: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Request re-upload of document
     */
    public function requestReupload(Request $request, $id)
    {
        $request->validate([
            'remarks' => 'required|string|max:500'
        ]);

        $document = Document::with('documentable')->findOrFail($id);
        $adminId = auth()->id() ?? 1;

        DB::beginTransaction();
        try {
            $document->status = 'reupload_requested';
            $document->rejection_reason = $request->remarks;
            $document->verified_by = $adminId;
            $document->verified_at = now();
            $document->save();

            // Audit log
            DocumentHistory::create([
                'document_id' => $document->id,
                'old_file_path' => $document->file_path,
                'new_file_path' => $document->file_path,
                'status' => 'reupload_requested',
                'action' => 'reupload_requested',
                'remarks' => $request->remarks,
                'action_by_type' => 'Admin',
                'action_by_id' => $adminId,
            ]);

            // Notify User
            Notification::create([
                'title' => 'Document Re-upload Requested',
                'message' => "Please re-upload your document '{$document->document_type}'. Note: {$request->remarks}",
                'target_audience' => strtolower(class_basename($document->documentable_type)),
                'status' => 'sent',
                'created_by' => 'Admin'
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Re-upload request sent successfully to user.',
                'data' => $document->fresh(['verifier', 'histories'])
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Failed to request re-upload: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get document audit & version history
     */
    public function history($id)
    {
        $histories = DocumentHistory::with('actionBy')
            ->where('document_id', $id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'status' => 'success',
            'data' => $histories
        ], 200);
    }
}

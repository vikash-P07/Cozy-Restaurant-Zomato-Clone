import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/profile_notifier.dart';

class DocumentsView extends ConsumerStatefulWidget {
  const DocumentsView({super.key});

  @override
  ConsumerState<DocumentsView> createState() => _DocumentsViewState();
}

class _DocumentsViewState extends ConsumerState<DocumentsView> {
  bool _uploading = false;
  String? _uploadingDocType;

  final List<Map<String, String>> _requiredDocs = [
    {'type': 'Driving License', 'desc': 'Permit to ride two-wheeler'},
    {'type': 'Aadhaar Card', 'desc': 'National identity document'},
    {'type': 'RC Book', 'desc': 'Vehicle registration certificate'},
    {'type': 'Insurance', 'desc': 'Third party or comprehensive insurance'},
    {'type': 'PUC Certificate', 'desc': 'Pollution under control check certificate'},
  ];

  Future<void> _pickAndUploadDocument(String docType) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 60);

    if (pickedFile != null) {
      setState(() {
        _uploading = true;
        _uploadingDocType = docType;
      });

      // Show expiry date selection dialog for DL, Insurance, and PUC
      String? expiryDate;
      if (['Driving License', 'Insurance', 'PUC Certificate'].contains(docType)) {
        if (mounted) {
          final date = await showDatePicker(
            context: context,
            initialDate: DateTime.now().add(const Duration(days: 365)),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 3650)),
            helpText: 'Select Document Expiry Date',
          );
          if (date != null) {
            expiryDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
          }
        }
      }

      // Upload file
      final success = await ref.read(profileNotifierProvider.notifier).uploadRiderDocument(
            docType,
            null, // document number can be validated by admin later
            pickedFile.path,
            expiryDate,
          );

      setState(() {
        _uploading = false;
        _uploadingDocType = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '$docType uploaded successfully!' : 'Upload failed. Please try again.'),
            backgroundColor: success ? const Color(0xFF2E7D32) : AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);
    final docsList = state.documents;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Document Management',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _uploading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    'Compressing & Uploading $_uploadingDocType...',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(profileNotifierProvider.notifier).fetchDocuments(),
              color: AppColors.primary,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _requiredDocs.length,
                itemBuilder: (context, index) {
                  final req = _requiredDocs[index];
                  final docType = req['type']!;
                  final docDesc = req['desc']!;

                  // Find match in uploaded documents
                  final uploaded = docsList.firstWhere(
                    (d) => d['document_type'].toString().toLowerCase() == docType.toLowerCase(),
                    orElse: () => null,
                  );

                  return _buildDocumentCard(docType, docDesc, uploaded);
                },
              ),
            ),
    );
  }

  Widget _buildDocumentCard(String type, String desc, dynamic uploaded) {
    String status = 'Missing';
    String? expiry;
    String? rejectionReason;

    if (uploaded != null) {
      status = uploaded['status'] ?? 'Pending';
      expiry = uploaded['expiry_date'];
      rejectionReason = uploaded['rejection_reason'];
    }

    Color badgeColor = AppColors.error;
    Color badgeText = Colors.white;

    switch (status.toLowerCase()) {
      case 'approved':
        badgeColor = const Color(0xFFE8F5E9);
        badgeText = const Color(0xFF2E7D32);
        break;
      case 'pending':
        badgeColor = const Color(0xFFFFF9E6);
        badgeText = const Color(0xFFB78103);
        break;
      case 'rejected':
        badgeColor = const Color(0xFFFFEBEE);
        badgeText = AppColors.error;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(color: badgeText, fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          if (expiry != null) ...[
            const SizedBox(height: 8),
            Text(
              'Expiry Date: $expiry',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
          if (rejectionReason != null && rejectionReason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Reason: $rejectionReason',
                style: const TextStyle(color: AppColors.error, fontSize: 11),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _pickAndUploadDocument(type),
            icon: const Icon(Icons.upload_file, size: 16),
            label: Text(
              uploaded != null ? 'Re-Upload Document' : 'Upload Document',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}

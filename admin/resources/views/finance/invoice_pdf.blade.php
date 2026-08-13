<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Payout Invoice</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            font-size: 14px;
            color: #333;
            line-height: 1.5;
            padding: 20px;
        }
        .header {
            border-bottom: 2px solid #E23744;
            padding-bottom: 15px;
            margin-bottom: 30px;
        }
        .logo {
            font-size: 24px;
            font-weight: bold;
            color: #E23744;
        }
        .title {
            text-align: right;
            font-size: 18px;
            font-weight: bold;
            color: #555;
            margin-top: -30px;
        }
        .details-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 30px;
        }
        .details-table td {
            padding: 6px 0;
        }
        .invoice-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 40px;
        }
        .invoice-table th, .invoice-table td {
            border: 1px solid #ddd;
            padding: 10px;
            text-align: left;
        }
        .invoice-table th {
            background-color: #f5f5f5;
            font-weight: bold;
        }
        .text-right {
            text-align: right !important;
        }
        .total-section {
            width: 100%;
            margin-top: 20px;
            border-top: 2px solid #333;
            padding-top: 15px;
        }
        .total-row {
            font-size: 16px;
            font-weight: bold;
            text-align: right;
        }
    </style>
</head>
<body>

    <div class="header">
        <div class="logo">COZY</div>
        <div class="title">{{ $data['type'] }}</div>
    </div>

    <table class="details-table">
        <tr>
            <td style="width: 60%;">
                <strong>Issued To:</strong><br>
                {{ $data['name'] }}<br>
                Partner ID: #PARTNER-{{ rand(1000, 9999) }}<br>
                Ecosystem Partner Network
            </td>
            <td style="width: 40%; text-align: right; vertical-align: top;">
                <strong>Invoice Date:</strong> {{ $data['date'] }}<br>
                <strong>Payout Period:</strong> {{ $data['period'] }}<br>
                <strong>Status:</strong> Paid (Processed)
            </td>
        </tr>
    </table>

    <table class="invoice-table">
        <thead>
            <tr>
                <th>Description</th>
                <th style="width: 25%;" class="text-right">Quantity / Info</th>
                <th style="width: 25%;" class="text-right">Amount</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td>Gross Revenue Earning</td>
                <td class="text-right">{{ $data['meta_value'] }} {{ $data['meta_label'] }}</td>
                <td class="text-right">₹{{ number_format($data['gross'], 2) }}</td>
            </tr>
            <tr>
                <td>{{ $data['deduction_label'] }}</td>
                <td class="text-right">-</td>
                <td class="text-right">₹{{ number_format($data['deductions'], 2) }}</td>
            </tr>
        </tbody>
    </table>

    <div class="total-section">
        <div class="total-row">
            Net Payout Amount: ₹{{ number_format($data['net'], 2) }}
        </div>
    </div>

    <div style="margin-top: 100px; text-align: center; font-size: 12px; color: #777;">
        This is a computer-generated document. No signature is required.
    </div>

</body>
</html>

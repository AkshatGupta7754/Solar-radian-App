import 'package:flutter/material.dart';
import '../../../core/models/quotation_model.dart';

class QuotationCard extends StatelessWidget {
  final Quotation quotation;
  final Function onDownload;
  final Function onDelete;
  final bool showDelete;

  QuotationCard({
    required this.quotation,
    required this.onDownload,
    required this.onDelete,
    this.showDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(quotation.customerName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(quotation.customerMobile),
            Text('${quotation.capacity} KW - ${quotation.systemType}'),
            Text('₹${quotation.totalAmount.toStringAsFixed(2)}'),
            Text('Created: ${_formatDate(quotation.createdAt)}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.download),
              onPressed: () => onDownload(),
            ),
            if (showDelete)
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => onDelete(),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

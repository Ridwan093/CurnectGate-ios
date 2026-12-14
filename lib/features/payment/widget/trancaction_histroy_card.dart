import 'package:curnectgate/core/config/estate_currency.dart';
import 'package:curnectgate/core/config/estate_time.dart';
import 'package:curnectgate/core/constants/asset_paths.dart';
import 'package:curnectgate/core/style/colors.dart';
import 'package:curnectgate/core/style/fontStyle.dart';
import 'package:curnectgate/features/payment/services/recipt_service.dart';
import 'package:curnectgate/features/payment/state_model/payment_model/history_model/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionCard extends StatelessWidget {
  final TransactionItem transaction;

  const TransactionCard({super.key, required this.transaction});

  static Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'successful':
      case 'paid':
      case 'completed':
        return AppColors.instance.teal500;
      case 'failed':
      case 'cancelled':
      case 'error':
        return AppColors.instance.error600;
      case 'pending':
      case 'processing':
        return AppColors.instance.yellow600;
      default:
        return AppColors.instance.black400;
    }
  }

  static bool _isSuccessStatus(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'successful':
      case 'paid':
      case 'completed':
        return true;
      default:
        return false;
    }
  }

  String _formatPrice(String price) {
    final number = double.tryParse(price) ?? 0.0;
    return NumberFormat('#,##0.00').format(number);
  }

  String _formatDate(String isoDate) {
    if (isoDate.trim().isEmpty) return '';
    final date = EstateTime.tryParse(isoDate);
    if (date == null) return isoDate;
    return DateFormat('dd MMM yyyy').format(date);
  }

  String _getTitle(String type) {
    switch (type.toLowerCase()) {
      case 'wallet_funding':
        return 'Wallet funding';
      case 'due_payment':
        return 'Due Payment';
      default:
        return transaction.description?.isNotEmpty == true
            ? transaction.description!
            : 'General Payment';
    }
  }

  String _getRawDate(String type, String paidAt, String createdAt) {
    if (type.toLowerCase() == 'due_payment' && paidAt.isNotEmpty) {
      return paidAt;
    }
    return createdAt.isNotEmpty ? createdAt : paidAt;
  }

  String _getPriceSign(String type, String price) {
    switch (type.toLowerCase()) {
      case 'wallet_funding':
        return '+$price';
      case 'due_payment':
        return '-$price';
      default:
        return price;
    }
  }

  Color _getAmountColor(String type, String status) {
    if (!_isSuccessStatus(status)) {
      return _getStatusColor(status);
    }
    switch (type.toLowerCase()) {
      case 'wallet_funding':
        return AppColors.instance.teal500;
      case 'due_payment':
      default:
        return AppColors.instance.black400;
    }
  }

  Widget _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'wallet_funding':
        return Icon(Icons.add, color: AppColors.instance.black600);
      case 'due_payment':
      default:
        return Image.asset(AssetPaths.maintenance, width: 20);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = transaction.transactionType ?? '';
    final status = (transaction.status ?? '').trim();
    final statusColor = _getStatusColor(status);
    final rawDate = _getRawDate(
      type,
      transaction.paidAt ?? '',
      transaction.createdAt ?? '',
    );

    return ListTile(
      onTap: () async {
        await showPaymentReceipt(context, transaction);
      },
      leading: CircleAvatar(
        backgroundColor: AppColors.instance.teal100,
        child: _getTypeIcon(type),
      ),
      title: Text(
        _getTitle(type),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: FontFamilies.interDisplay,
          color: AppColors.instance.black600,
          fontSize: 13,
          fontWeight: FontFamilies.bold,
        ),
      ),
      subtitle: Text(
        _formatDate(rawDate),
        style: TextStyle(
          fontFamily: FontFamilies.interDisplay,
          fontSize: 10,
          color: AppColors.instance.black300,
          fontWeight: FontFamilies.medium,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _getPriceSign(
              type,
              '${EstateCurrency.symbol}${_formatPrice(transaction.amount ?? '')}',
            ),
            style: TextStyle(
              fontFamily: FontFamilies.interDisplay,
              color: _getAmountColor(type, status),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              (status.isNotEmpty ? status : 'Pending').toUpperCase(),
              style: TextStyle(
                fontFamily: FontFamilies.interDisplay,
                color: statusColor,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

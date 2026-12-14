// tab_contents.dart
import 'package:curnectgate/features/payment/state_model/payment_model/history_model/transaction_item.dart';
import 'package:curnectgate/features/payment/widget/trancaction_histroy_card.dart';
import 'package:flutter/material.dart';

class AllTabContent extends StatelessWidget {
  final List<TransactionItem>? data;
  const AllTabContent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final items = data ?? const <TransactionItem>[];
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return TransactionCard(transaction: items[index]);
      },
    );
  }
}

class DueTabContent extends StatelessWidget {
  final List<TransactionItem>? data;
  const DueTabContent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Filter only due payments
    final dueList =
        data
            ?.where(
              (item) => item.transactionType?.toLowerCase() == "due_payment",
            )
            .toList() ??
        [];

    return AllTabContent(data: dueList);
  }
}

class DepositTabContent extends StatelessWidget {
  final List<TransactionItem>? data;
  const DepositTabContent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Filter only wallet funding
    final depositList =
        data
            ?.where(
              (item) => item.transactionType?.toLowerCase() == "wallet_funding",
            )
            .toList() ??
        [];

    return AllTabContent(data: depositList);
  }
}

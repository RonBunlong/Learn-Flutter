import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_bloc.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_event.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_state.dart';
import 'package:vibebuy/features/profile/presentation/widgets/order_card.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/empty_state_widget.dart';
import 'package:vibebuy/shared/widgets/error_display_widget.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    // We provide the BLoC here. The create method will only be called once.
    return BlocProvider(
      create: (context) => sl<OrderHistoryBloc>(),
      child: const _OrderHistoryView(),
    );
  }
}

// The actual UI is a separate StatefulWidget to manage its lifecycle correctly.
class _OrderHistoryView extends StatefulWidget {
  const _OrderHistoryView();

  @override
  State<_OrderHistoryView> createState() => _OrderHistoryViewState();
}

class _OrderHistoryViewState extends State<_OrderHistoryView> {
  @override
  void initState() {
    super.initState();
    // When the page first loads, dispatch the event to fetch the orders.
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<OrderHistoryBloc>().add(FetchOrderHistory(userId: authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myOrders),
      ),
      body: BlocBuilder<OrderHistoryBloc, OrderHistoryState>(
        builder: (context, state) {
          final authState = context.watch<AuthBloc>().state;
          if (authState is! AuthAuthenticated) {
            return const ErrorDisplayWidget(message: 'You must be logged in to view your orders.');
          }

          if (state is OrderHistoryLoading || state is OrderHistoryInitial) {
            return const LoadingIndicator();
          }
          if (state is OrderHistoryError) {
            return ErrorDisplayWidget(message: state.message);
          }
          if (state is OrderHistoryLoaded) {
            if (state.orders.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.receipt_long,
                message: 'You have no past orders.',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: state.orders.length,
              itemBuilder: (context, index) {
                return OrderCard(order: state.orders[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

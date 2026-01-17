import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:bloc/bloc.dart';
import 'package:core/exceptions/dash_exception.dart';
import 'package:core/models/wallet.dart';
import 'package:core/repositories/wallet_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc() : super(WalletInitialState()) {
    on<WalletLoadEvent>(_onWalletLoadEvent);
    on<WalletResetEvent>(_onWalletResetEvent);
  }

  bool eventSent = false;

  void _onWalletLoadEvent(WalletLoadEvent event, Emitter<WalletState> emit) async {
    try {
      if (FirebaseAuth.instance.currentUser?.isAnonymous ?? false) {
        emit(WalletLoadedState(balance: 0, transactions: const []));
        return;
      }

      Wallet wallet = await WalletRepository().getWalletBalance();

      emit(WalletLoadedState(balance: wallet.balance, transactions: null));

      if (!eventSent || event.sendEvent) {
        AnalyticsService.instance?.sendEvent(AnalyticsEvent.walletBalance, {
          AnalyticsTrackingProperties.walletBalance.name: wallet.balance,
        });
        eventSent = true;
      }

      try {
        List<WalletTransaction>? transactions =
            await WalletRepository().fetchUserWalletTransactions(['CREDIT', 'DEBIT']);
        emit(WalletLoadedState(
          balance: wallet.balance,
          transactions: transactions,
        ));
      } catch (_) {
        //Not throwing error since transactions are only used in transactions screen
        //and don't want to break features like episode unlock for it.
      }
    } on DashException catch (e) {
      emit(WalletErrorState(dashExceptionType: e.dashExceptionType));
    } catch (e) {
      emit(WalletErrorState(dashExceptionType: DashExceptionType.unknown));
    }
  }

  Future<void> awaitWalletLoad() {
    Completer<void> completer = Completer();
    stream.listen((state) {
      if (state is WalletLoadedState) {
        if (!completer.isCompleted) completer.complete();
      }
    });
    return completer.future;
  }

  void _onWalletResetEvent(WalletResetEvent event, Emitter<WalletState> emit) async {
    emit(WalletInitialState());
  }

  int? get balance {
    if (state is WalletLoadedState) {
      return (state as WalletLoadedState).balance;
    }
    return null;
  }
}

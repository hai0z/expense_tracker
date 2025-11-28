import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/wallet.dart';
import '../../../domain/repositories/wallet_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository _walletRepository;

  WalletBloc({required WalletRepository walletRepository})
    : _walletRepository = walletRepository,
      super(const WalletState()) {
    on<LoadWallets>(_onLoadWallets);
    on<AddWallet>(_onAddWallet);
    on<UpdateWallet>(_onUpdateWallet);
    on<DeleteWallet>(_onDeleteWallet);
    on<SelectWallet>(_onSelectWallet);
  }

  Future<void> _onLoadWallets(
    LoadWallets event,
    Emitter<WalletState> emit,
  ) async {
    emit(state.copyWith(status: WalletStatus.loading));
    try {
      final wallets = await _walletRepository.getAllWallets();
      final totalBalance = await _walletRepository.getTotalBalance();
      final defaultWallet = await _walletRepository.getDefaultWallet();

      emit(
        state.copyWith(
          status: WalletStatus.success,
          wallets: wallets,
          totalBalance: totalBalance,
          selectedWallet:
              defaultWallet ?? (wallets.isNotEmpty ? wallets.first : null),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WalletStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddWallet(AddWallet event, Emitter<WalletState> emit) async {
    try {
      await _walletRepository.addWallet(event.wallet);
      add(LoadWallets());
    } catch (e) {
      emit(
        state.copyWith(
          status: WalletStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateWallet(
    UpdateWallet event,
    Emitter<WalletState> emit,
  ) async {
    try {
      await _walletRepository.updateWallet(event.wallet);
      add(LoadWallets());
    } catch (e) {
      emit(
        state.copyWith(
          status: WalletStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteWallet(
    DeleteWallet event,
    Emitter<WalletState> emit,
  ) async {
    try {
      await _walletRepository.deleteWallet(event.id);
      add(LoadWallets());
    } catch (e) {
      emit(
        state.copyWith(
          status: WalletStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onSelectWallet(SelectWallet event, Emitter<WalletState> emit) {
    emit(state.copyWith(selectedWallet: event.wallet));
  }
}

part of 'login_cubit.dart';

class LoginState extends Equatable {
  const LoginState({
    this.phone = '',
    this.email = '',
    this.password = '',
    this.resentToken,
    this.smsCode,
    this.isLoading = false,
    this.errorMessage,
    this.userName = '',
    // this.errorLoginType,
    this.verificationId,
    // this.loginInitiateSource,
    this.referralCode = '',
    this.referrerId = '',
    this.smsVerified = false,
    this.newUser = true,
  });

  final String? email;
  final String? phone;
  final int? resentToken;
  final String password;
  final bool isLoading;

  // final LoginType? errorLoginType;
  final String? errorMessage;
  final String userName;
  final String? verificationId;
  final String? smsCode;

  // final DashBottomSheetSource? loginInitiateSource;
  final String? referralCode;
  final String? referrerId;
  final bool? smsVerified;
  final bool? newUser;

  @override
  List<Object> get props => [
        email ?? '',
        password,
        userName,
        isLoading,
        errorMessage ?? '',
        // errorLoginType ?? '',
        phone ?? '',
        verificationId ?? '',
        smsCode ?? '',
        // loginInitiateSource ?? '',
        referralCode ?? '',
        referrerId ?? '',
        smsVerified ?? false,
        newUser ?? true
      ];

  LoginState copyWith({
    String? name,
    String? phone,
    String? email,
    String? password,
    String? smsCode,
    bool? isLoading,
    int? resentToken,
    String? errorMessage,
    String? userName,
    String? verificationId,
    // LoginType? errorLoginType,
    // DashBottomSheetSource? loginInitiateSource,
    String? referralCode,
    String? referrerId,
    bool? smsVerified,
    bool? newUser,
  }) {
    return LoginState(
        email: email ?? this.email,
        phone: phone ?? this.phone,
        smsCode: smsCode ?? this.smsCode,
        resentToken: resentToken ?? this.resentToken,
        verificationId: verificationId ?? this.verificationId,
        password: password ?? this.password,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage ?? this.errorMessage,
        userName: userName ?? this.userName,
        // errorLoginType: errorLoginType ?? this.errorLoginType,
        // loginInitiateSource: loginInitiateSource ?? this.loginInitiateSource,
        referralCode: referralCode ?? this.referralCode,
        referrerId: referrerId ?? this.referrerId,
        smsVerified: smsVerified ?? false,
        newUser: newUser ?? true);
  }
}

part of 'cubit.dart';

abstract class ScanStates {}

class ScanLoading extends ScanStates {}

class ScanPickStep extends ScanStates {}

class ScanLoaded extends ScanStates {}

class ScanInitial extends ScanStates {}

class ScanFailure extends ScanStates {
  String msg = '';
  ScanFailure({required this.msg});
}

class ScanSuccess extends ScanStates {
  String msg = '';
  ScanSuccess({required this.msg});
}

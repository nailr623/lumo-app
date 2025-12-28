enum LumoStatus { initial, loading, success, error }

class LumoState<T> {
  final LumoStatus status;
  final T? data;
  final String? errorMessage;

  LumoState({required this.status, this.data, this.errorMessage});

  factory LumoState.initial() => LumoState(status: LumoStatus.initial);
  factory LumoState.loading() => LumoState(status: LumoStatus.loading);
  factory LumoState.success(T data) =>
      LumoState(status: LumoStatus.success, data: data);
  factory LumoState.error(String message) =>
      LumoState(status: LumoStatus.error, errorMessage: message);

  bool get isInitial => status == LumoStatus.initial;
  bool get isLoading => status == LumoStatus.loading;
  bool get isSuccess => status == LumoStatus.success;
  bool get isError => status == LumoStatus.error;
}


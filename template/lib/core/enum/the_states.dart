/// Lifecycle of an API-driven piece of state.
enum TheStates {
  initial,
  loading,
  success,
  error,
  loadingMore;

  bool get isLoading => this == TheStates.loading;
  bool get isSuccess => this == TheStates.success;
  bool get isError => this == TheStates.error;
  bool get isLoadingMore => this == TheStates.loadingMore;
}

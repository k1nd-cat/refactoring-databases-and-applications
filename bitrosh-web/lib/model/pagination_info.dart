class PaginationInfo {
  int totalElements;
  int totalPages;

  PaginationInfo(this.totalElements, this.totalPages);
}

class PaginationParams {
  int page;
  final int size;

  PaginationParams(this.page, this.size);

  void nextPage() => page += 1;
}
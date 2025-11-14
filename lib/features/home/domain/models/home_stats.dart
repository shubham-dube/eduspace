class HomeStats {
  final int totalStudents;
  final int activeBatches;
  final int pendingHomework;
  final int pendingTests;

  HomeStats({
    this.totalStudents = 0,
    this.activeBatches = 0,
    this.pendingHomework = 0,
    this.pendingTests = 0,
  });

  HomeStats copyWith({
    int? totalStudents,
    int? activeBatches,
    int? pendingHomework,
    int? pendingTests,
  }) {
    return HomeStats(
      totalStudents: totalStudents ?? this.totalStudents,
      activeBatches: activeBatches ?? this.activeBatches,
      pendingHomework: pendingHomework ?? this.pendingHomework,
      pendingTests: pendingTests ?? this.pendingTests,
    );
  }
}
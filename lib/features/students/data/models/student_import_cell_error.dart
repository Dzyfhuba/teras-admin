// BEGIN TASK task-05-student-excel-import
class StudentImportCellError {
  const StudentImportCellError({
    required this.sheet,
    required this.row,
    required this.reason,
  });

  final String sheet;
  final int row;
  final String reason;
}
// END TASK task-05-student-excel-import

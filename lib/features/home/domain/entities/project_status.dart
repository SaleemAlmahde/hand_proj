enum ProjectStatus {
  ongoing,
  completed,
  seasonal;

  static ProjectStatus fromValue(String value) {
    return ProjectStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => throw FormatException('Unknown project status: $value'),
    );
  }
}

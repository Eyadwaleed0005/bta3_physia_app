abstract final class ExamRemoteIdentifierValidator {
  const ExamRemoteIdentifierValidator._();

  static String validate(String value) {
    final normalizedValue = value.trim();

    if (normalizedValue.isEmpty) {
      throw const FormatException('Exam identifier must not be empty.');
    }

    return normalizedValue;
  }
}

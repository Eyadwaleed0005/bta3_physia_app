abstract final class ExamAttemptIdentifierValidator {
  const ExamAttemptIdentifierValidator._();

  static String validate(String value) {
    final normalizedValue = value.trim();

    if (normalizedValue.isEmpty) {
      throw const FormatException('Exam attempt identifier must not be empty.');
    }

    return normalizedValue;
  }
}

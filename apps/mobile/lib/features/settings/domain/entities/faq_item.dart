import 'package:equatable/equatable.dart';

final class FaqItem extends Equatable {
  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    this.category,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['id'] as String? ?? '',
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      category: json['category'] as String?,
    );
  }

  final String id;
  final String question;
  final String answer;
  final String? category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
        if (category != null) 'category': category,
      };

  @override
  List<Object?> get props => [id, question, answer, category];
}

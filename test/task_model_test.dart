import 'package:flutter_test/flutter_test.dart';
import 'package:khalid_app/core/constants.dart';
import 'package:khalid_app/models/task.dart';

void main() {
  test('Task copyWith updates selected fields', () {
    final original = Task(
      id: '1',
      title: 'Math homework',
      description: 'Chapter 3',
      category: TaskCategory.school.name,
      dueDate: DateTime(2026, 4, 30),
      isCompleted: false,
      createdAt: DateTime(2026, 4, 27),
    );

    final updated = original.copyWith(
      title: 'Science homework',
      isCompleted: true,
      clearDueDate: true,
    );

    expect(updated.id, original.id);
    expect(updated.title, 'Science homework');
    expect(updated.description, 'Chapter 3');
    expect(updated.category, TaskCategory.school.name);
    expect(updated.dueDate, isNull);
    expect(updated.isCompleted, isTrue);
  });

  test('Task category mapping uses enum names', () {
    final task = Task(
      id: '2',
      title: 'Clean room',
      category: TaskCategory.personal.name,
      createdAt: DateTime(2026, 4, 27),
    );

    expect(task.taskCategory, TaskCategory.personal);
  });
}

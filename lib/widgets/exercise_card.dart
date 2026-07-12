import 'package:flutter/material.dart';

import '../data/exercise_library.dart';

class ExerciseCard extends StatelessWidget {
  final ExerciseStep exercise;

  const ExerciseCard({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const CircleAvatar(child: Icon(Icons.fitness_center)),
        title: Text(exercise.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(exercise.repsAndSets),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: exercise.steps
                  .asMap()
                  .entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('${e.key + 1}. ${e.value}'),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'subject.dart';
class PlanEntry {
  final SubjectModel subject;
  final double hoursPerDay;

  PlanEntry({required this.subject, required this.hoursPerDay});
}

double roundToNearestFiveMin(double hours) {
  final multiplier = 12.0;
  return (hours * multiplier).round() / multiplier;
}


List<PlanEntry> calculateDailyPlan({
  required List<SubjectModel> subjects,
  required double hoursPerDay,
}) {
  if (subjects.isEmpty) return [];


  final weights = subjects.map((s) => s.combinedWeight()).toList();
  final totalWeight = weights.fold(0.0, (a, b) => a + b);

  if (totalWeight <= 0.0 || hoursPerDay <= 0.0) {
    return subjects.map((s) => PlanEntry(subject: s, hoursPerDay: 0.0)).toList();
  }


  List<PlanEntry> raw = [];
  for (int i = 0; i < subjects.length; i++) {
    final share = (weights[i] / totalWeight) * hoursPerDay;
    raw.add(PlanEntry(subject: subjects[i], hoursPerDay: share));
  }


  List<PlanEntry> rounded = raw
      .map((e) => PlanEntry(subject: e.subject, hoursPerDay: roundToNearestFiveMin(e.hoursPerDay)))
      .toList();

  double roundedTotal = rounded.fold(0.0, (a, b) => a + b.hoursPerDay);
  double diff = roundToNearestFiveMin(hoursPerDay) - roundedTotal;


  int maxIterations = 100;
  double chunk = 1.0 / 12.0; // 5 minutes in hours

  while ((diff).abs() >= 0.0001 && maxIterations-- > 0) {
    bool madeChange = false;
    for (int i = 0; i < rounded.length; i++) {
      if (diff.abs() < 0.0001) break;

      if (diff > 0) {
        rounded[i] = PlanEntry(subject: rounded[i].subject, hoursPerDay: rounded[i].hoursPerDay + chunk);
        diff -= chunk;
        madeChange = true;
      } else if (diff < 0 && rounded[i].hoursPerDay - chunk >= 0.0) {
        rounded[i] = PlanEntry(subject: rounded[i].subject, hoursPerDay: rounded[i].hoursPerDay - chunk);
        diff += chunk;
        madeChange = true;
      }
    }
    if (!madeChange) break;
  }


  rounded = rounded
      .map((e) => PlanEntry(subject: e.subject, hoursPerDay: e.hoursPerDay < 0 ? 0.0 : e.hoursPerDay))
      .toList();

  return rounded;
}
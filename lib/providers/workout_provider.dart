import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';
import '../models/timer_type.dart';

class WorkoutProvider extends ChangeNotifier {
  static const int maxSavedTimers = 10;
  
  List<Workout> _savedTimers = [];
  
  // Store last edited workout for each timer type
  Workout? _lastTabataWorkout;
  Workout? _lastRoundsWorkout;

  List<Workout> get savedTimers => _savedTimers;
  
  bool get canSaveMore => _savedTimers.length < maxSavedTimers;
  
  int get savedCount => _savedTimers.length;
  
  // Get the last edited workout for a timer type, or default if none
  Workout getWorkoutForType(TimerType type) {
    switch (type) {
      case TimerType.tabata:
        return _lastTabataWorkout ?? Workout.tabata();
      case TimerType.rounds:
        return _lastRoundsWorkout ?? Workout.rounds();
    }
  }
  
  // Save the last edited workout for a timer type
  Future<void> setLastEditedWorkout(Workout workout) async {
    switch (workout.type) {
      case TimerType.tabata:
        _lastTabataWorkout = workout;
        break;
      case TimerType.rounds:
        _lastRoundsWorkout = workout;
        break;
    }
    await _persistLastEdited();
    notifyListeners();
  }

  Future<void> loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson = prefs.getStringList('saved_timers') ?? [];
    
    _savedTimers = workoutsJson
        .map((json) => Workout.fromJson(jsonDecode(json)))
        .toList();
    
    // Sort by creation date, newest first
    _savedTimers.sort((a, b) {
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    
    // Load last edited workouts
    final lastTabataJson = prefs.getString('last_tabata_workout');
    final lastRoundsJson = prefs.getString('last_rounds_workout');
    
    if (lastTabataJson != null) {
      _lastTabataWorkout = Workout.fromJson(jsonDecode(lastTabataJson));
    }
    if (lastRoundsJson != null) {
      _lastRoundsWorkout = Workout.fromJson(jsonDecode(lastRoundsJson));
    }
    
    notifyListeners();
  }

  Future<void> saveWorkout(Workout workout) async {
    final index = _savedTimers.indexWhere((w) => w.id == workout.id);
    
    if (index >= 0) {
      _savedTimers[index] = workout;
    } else {
      _savedTimers.insert(0, workout);
    }
    
    await _persistWorkouts();
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    _savedTimers.removeWhere((w) => w.id == id);
    await _persistWorkouts();
    notifyListeners();
  }

  Future<void> _persistWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson = _savedTimers
        .map((w) => jsonEncode(w.toJson()))
        .toList();
    await prefs.setStringList('saved_timers', workoutsJson);
  }
  
  Future<void> _persistLastEdited() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (_lastTabataWorkout != null) {
      await prefs.setString('last_tabata_workout', jsonEncode(_lastTabataWorkout!.toJson()));
    }
    if (_lastRoundsWorkout != null) {
      await prefs.setString('last_rounds_workout', jsonEncode(_lastRoundsWorkout!.toJson()));
    }
  }
}

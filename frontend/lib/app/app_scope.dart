import 'package:flutter/material.dart';
import 'package:frontend/ui/features/auth/view_models/auth_view_model.dart';
import 'package:frontend/ui/features/organizer/view_models/organizer_view_model.dart';

/// Lightweight dependency scope exposing EventFlex ViewModels across routes.
class EventFlexScope extends InheritedWidget {
  const EventFlexScope({
    super.key,
    required this.authViewModel,
    required this.organizerViewModel,
    required super.child,
  });

  final AuthViewModel authViewModel;
  final OrganizerViewModel organizerViewModel;

  static EventFlexScope of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<EventFlexScope>();
    assert(scope != null, 'No EventFlexScope found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(EventFlexScope oldWidget) {
    return authViewModel != oldWidget.authViewModel ||
        organizerViewModel != oldWidget.organizerViewModel;
  }
}

import 'package:flutter/material.dart';
import 'package:frontend/app/app_scope.dart';
import 'package:frontend/data/repositories/auth_repository.dart';
import 'package:frontend/data/repositories/organizer_repository.dart';
import 'package:frontend/data/services/auth_service.dart';
import 'package:frontend/data/services/api_auth_service.dart';
import 'package:frontend/data/services/organizer_data_service.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';
import 'package:frontend/ui/features/auth/view_models/auth_view_model.dart';
import 'package:frontend/ui/features/organizer/view_models/organizer_view_model.dart';
import 'package:frontend/ui/features/role_selection/views/role_selection_screen.dart';

/// Root EventFlex application widget configuring theme, repositories,
/// ViewModels, and the initial Role Selection entry screen.
class EventFlexApp extends StatefulWidget {
  const EventFlexApp({
    super.key,
    this.authService,
    this.organizerDataService,
  });

  final AuthService? authService;
  final OrganizerDataService? organizerDataService;

  @override
  State<EventFlexApp> createState() => _EventFlexAppState();
}

class _EventFlexAppState extends State<EventFlexApp> {
  late final AuthViewModel _authViewModel;
  late final OrganizerViewModel _organizerViewModel;

  @override
  void initState() {
    super.initState();
    _authViewModel = AuthViewModel(
      authRepository: AuthRepository(
        authService: widget.authService ?? ApiAuthService(),
      ),
    );
    _organizerViewModel = OrganizerViewModel(
      repository: OrganizerRepository(
        dataService:
            widget.organizerDataService ?? const MockOrganizerDataService(),
      ),
    );
  }

  @override
  void dispose() {
    _authViewModel.dispose();
    _organizerViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EventFlexScope(
      authViewModel: _authViewModel,
      organizerViewModel: _organizerViewModel,
      child: MaterialApp(
        title: 'EventFlex',
        debugShowCheckedModeBanner: false,
        theme: EventFlexTheme.lightTheme,
        home: const RoleSelectionScreen(),
      ),
    );
  }
}

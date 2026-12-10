import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import 'users_model.dart';
import 'widgets/users_content.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_loading_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel?>();
    final city = settings?.city;
    if (model.loading && model.items.isEmpty) {
      return const UsersLoadingView();
    }
    final error = model.error;
    if (error != null) return _errorView(error, model.load);
    return UsersContent(
      items: model.items,
      city: city,
      fromCache: model.fromCache,
      onRetry: model.load,
      onCityChanged: settings?.setCity ?? _ignoreCity,
    );
  }

  Future<void> _ignoreCity(String? _) async {}

  Widget _errorView(ApiException error, Future<void> Function() retry) {
    return switch (error) {
      NoConnectionException() => UsersErrorView(
        title: 'No connection',
        message: 'Check your network and try again.',
        icon: Icons.wifi_off,
        onRetry: retry,
      ),
      NotFoundException() => UsersErrorView(
        title: 'Users not found',
        message: 'The server returned 404.',
        onRetry: retry,
      ),
      UnauthorizedException() => UsersErrorView(
        title: 'Unauthorized',
        message: 'Sign in and try again.',
        onRetry: retry,
      ),
      ServerException(:final status) => UsersErrorView(
        title: 'Server error ($status)',
        message: 'The server could not complete the request.',
        onRetry: retry,
      ),
      BadResponseException() => UsersErrorView(
        title: 'Unexpected response',
        message: 'The server returned malformed data.',
        onRetry: retry,
      ),
    };
  }
}

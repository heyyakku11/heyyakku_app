import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yakku/core/network/internet_status.dart';
import 'package:yakku/presentation/cubit/internet/internet_cubit.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Listens for connectivity changes and shows toast popups.
///
/// Offline → "No internet connection" toast.
/// Back online (after being offline) → "Internet connection restored".
/// Does not block or reshape the app layout.
class InternetStatusListener extends StatefulWidget {
  const InternetStatusListener({super.key, required this.child});

  final Widget? child;

  @override
  State<InternetStatusListener> createState() => _InternetStatusListenerState();
}

class _InternetStatusListenerState extends State<InternetStatusListener> {
  /// Avoids "restored" on cold start when the cubit boots as offline then
  /// settles online after [InternetCubit.initialize].
  bool _sawOfflineWhileMounted = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<InternetCubit, InternetStatus>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, status) {
        if (status == InternetStatus.offline) {
          _sawOfflineWhileMounted = true;
          AppToast.show(
            'No internet connection',
            detail: 'Please check your network connection.',
          );
          return;
        }

        if (!_sawOfflineWhileMounted || status != InternetStatus.online) {
          return;
        }

        AppToast.show(
          'Internet connection restored',
          duration: const Duration(seconds: 2),
        );
      },
      child: widget.child ?? const SizedBox.shrink(),
    );
  }
}

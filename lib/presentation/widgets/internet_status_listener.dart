import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yakku/core/network/internet_status.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/cubit/internet/internet_cubit.dart';

/// Pins a "No internet connection" bar to the top of every screen while the
/// device is offline, and removes it once the connection is back.
class InternetStatusListener extends StatelessWidget {
  const InternetStatusListener({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InternetCubit, InternetStatus>(
      builder: (context, status) {
        final offline = status == InternetStatus.offline;
        final screen = child ?? const SizedBox.shrink();
        if (!offline) return screen;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _NoInternetBanner(),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: screen,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Full-width header strip. Stays in place for as long as the device is offline.
class _NoInternetBanner extends StatelessWidget {
  const _NoInternetBanner();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: YakkuPalette.Error,
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: const SizedBox(
          height: 50,
          width: double.infinity,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'No internet connection',
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: YakkuPalette.white,
                  fontSize: 13,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

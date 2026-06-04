import 'package:flutter/material.dart';

enum AppTransition {
  scaleFade,
  fade,
  slideFromRight,
}

class AppNavigator {
  AppNavigator._();

  static const Duration _defaultDuration = Duration(milliseconds: 350);
  static const Duration _fastDuration    = Duration(milliseconds: 220);

  static Future<T?> push<T>(
      BuildContext context,
      Widget screen, {
        AppTransition transition = AppTransition.scaleFade,
      }) {
    return Navigator.of(context).push<T>(
      _buildRoute(screen, transition),
    );
  }

  static Future<T?> pushAndClearStack<T>(
      BuildContext context,
      Widget screen, {
        AppTransition transition = AppTransition.fade,
      }) {
    return Navigator.of(context).pushAndRemoveUntil<T>(
      _buildRoute(screen, transition),
          (route) => false,
    );
  }

  static void pop<T>(BuildContext context, [T? result]) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(result);
    }
  }

  static PageRouteBuilder<T> _buildRoute<T>(
      Widget screen,
      AppTransition transition,
      ) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionDuration: _defaultDuration,
      reverseTransitionDuration: _fastDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return switch (transition) {
          AppTransition.scaleFade      => _scaleFade(animation, child),
          AppTransition.fade           => _fade(animation, child),
          AppTransition.slideFromRight => _slideFromRight(animation, secondaryAnimation, child),
        };
      },
    );
  }

  static Widget _scaleFade(Animation<double> animation, Widget child) {
    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
    );

    final scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      ),
    );

    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  static Widget _fade(Animation<double> animation, Widget child) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    );
  }

  static Widget _slideFromRight(
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
      ) {
    final slide = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    ));

    final secondarySlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.25, 0.0),
    ).animate(CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeInCubic,
    ));

    return SlideTransition(
      position: secondarySlide,
      child: SlideTransition(position: slide, child: child),
    );
  }
}
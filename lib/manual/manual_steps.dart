import 'package:flutter/material.dart';

import '../core/steps_controller.dart';
import '../core/steps_theme.dart';
import 'manual_screen.dart';

/// A full screen, swipeable onboarding flow built from [ManualScreen]s.
///
/// The widget shows a [PageView] with the given [screens], a row of page
/// indicator dots and navigation controls. On the last screen an exit button is
/// shown instead of the "next" button.
///
/// ```dart
/// ManualSteps(
///   onExit: () => Navigator.pop(context),
///   screens: const [
///     ManualScreen(content: Text('Welcome')),
///     ManualScreen(content: Text('All set')),
///   ],
/// )
/// ```
class ManualSteps extends StatefulWidget {
  /// The screens displayed by the widget. Must contain at least two screens.
  final List<ManualScreen> screens;

  /// Background color painted behind the screens.
  final Color backgroundColor;

  /// Style applied to the navigation buttons.
  ///
  /// Defaults to white filled buttons with a black foreground.
  final ButtonStyle? buttonStyle;

  /// Color of the inactive page indicator dots.
  final Color? dotColor;

  /// Color of the active page indicator dot.
  final Color? selectedDotColor;

  /// Called when the exit button on the last screen is pressed.
  final VoidCallback? onExit;

  /// Label of the exit button.
  final Text exitText;

  /// Index of the screen shown when the widget is first built.
  ///
  /// Defaults to `0` and is ignored when a [controller] is provided, in which
  /// case the controller's `currentStep` is used instead.
  final int initialPage;

  /// Called with the new index whenever the visible page changes.
  final ValueChanged<int>? onPageChanged;

  /// Called when the skip button is pressed.
  ///
  /// The skip button is only shown when this callback is not `null`.
  final VoidCallback? onSkip;

  /// Label of the skip button. Defaults to `Text('Skip')`.
  final Widget? skipText;

  /// Whether tapping a page indicator dot navigates to that page.
  final bool allowDotTap;

  /// Optional controller used to read and change the current page.
  ///
  /// When provided, the controller's `currentStep` is kept in sync with the
  /// visible page. The controller is never disposed by this widget.
  final StepsController? controller;

  /// Theme applied to this widget.
  ///
  /// Overrides a [StepsTheme] ancestor but is overridden by explicit widget
  /// parameters such as [dotColor] and [buttonStyle].
  final StepsThemeData? theme;

  /// Scroll physics forwarded to the internal [PageView].
  final ScrollPhysics? physics;

  /// Diameter of the inactive page indicator dots.
  ///
  /// Overrides [StepsThemeData.dotSize].
  final double? dotSize;

  /// Diameter of the active page indicator dot.
  ///
  /// Overrides [StepsThemeData.activeDotSize].
  final double? activeDotSize;

  /// Horizontal spacing between page indicator dots.
  ///
  /// Overrides [StepsThemeData.dotSpacing].
  final double? dotSpacing;

  /// Icon of the next button.
  ///
  /// Defaults to [Icons.chevron_right].
  final Widget? nextIcon;

  /// Icon of the previous button.
  ///
  /// Defaults to [Icons.chevron_left].
  final Widget? previousIcon;

  /// Builds a custom page indicator dot.
  ///
  /// Receives the current [index], whether it [isActive] and an [onTap]
  /// callback that navigates to the page. [onTap] is `null` when
  /// [allowDotTap] is disabled.
  final Widget Function(
    BuildContext context,
    int index,
    bool isActive,
    VoidCallback? onTap,
  )? dotBuilder;

  /// Replaces the default bottom navigation controls.
  ///
  /// The callbacks are `null` when the corresponding action is unavailable:
  /// [onPrevious] on the first page, [onNext] on the last page, [onSkip] when
  /// no [onSkip] callback was provided or on the last page, and [onExit] unless
  /// the last page is visible.
  final Widget Function(
    BuildContext context,
    int currentPage,
    int totalPages,
    VoidCallback? onPrevious,
    VoidCallback? onNext,
    VoidCallback? onSkip,
    VoidCallback? onExit,
  )? controlsBuilder;

  /// Builds a custom widget for each screen.
  ///
  /// Replaces the default rendering of the matching [ManualScreen].
  final Widget Function(
    BuildContext context,
    ManualScreen screen,
    int index,
  )? pageBuilder;

  /// Creates a manual onboarding flow.
  ///
  /// [screens] must contain at least two screens, which is validated when the
  /// widget is mounted.
  const ManualSteps({
    super.key,
    required this.screens,
    this.backgroundColor = Colors.red,
    this.buttonStyle,
    this.dotColor,
    this.selectedDotColor,
    this.onExit,
    this.exitText = const Text('Exit'),
    this.initialPage = 0,
    this.onPageChanged,
    this.onSkip,
    this.skipText,
    this.allowDotTap = true,
    this.controller,
    this.theme,
    this.physics,
    this.dotSize,
    this.activeDotSize,
    this.dotSpacing,
    this.nextIcon,
    this.previousIcon,
    this.dotBuilder,
    this.controlsBuilder,
    this.pageBuilder,
  }) : assert(initialPage >= 0, 'initialPage must not be negative.');

  @override
  State<ManualSteps> createState() => _ManualStepsState();
}

class _ManualStepsState extends State<ManualSteps> {
  late final PageController _pageController;

  late int _currentPage;

  @override
  void initState() {
    super.initState();
    if (widget.screens.length < 2) {
      throw StateError(
        'ManualSteps requires at least 2 screens, '
        'but received ${widget.screens.length}.',
      );
    }

    _syncControllerTotalSteps();

    final initialPage = widget.controller?.currentStep ?? widget.initialPage;
    _currentPage = _clampPage(initialPage);

    _pageController = PageController(initialPage: _currentPage)
      ..addListener(_handlePageScroll);
    widget.controller?.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ManualSteps oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      _syncControllerTotalSteps();
      widget.controller?.addListener(_handleControllerChanged);

      final step = widget.controller?.currentStep;
      _currentPage = _clampPage(step ?? _currentPage);
      if (step != null && _pageController.hasClients) {
        _pageController.jumpToPage(_currentPage);
      }
    } else {
      _syncControllerTotalSteps();
    }

    if (_currentPage >= widget.screens.length && widget.screens.isNotEmpty) {
      _currentPage = widget.screens.length - 1;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentPage);
      }
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _pageController
      ..removeListener(_handlePageScroll)
      ..dispose();
    super.dispose();
  }

  /// Keeps an external controller aligned with the number of screens.
  void _syncControllerTotalSteps() {
    final controller = widget.controller;
    if (controller != null &&
        controller.totalSteps != widget.screens.length &&
        widget.screens.length >= 2) {
      controller.setTotalSteps(widget.screens.length);
    }
  }

  int _clampPage(int page) {
    if (page < 0) {
      return 0;
    }
    if (page >= widget.screens.length) {
      return widget.screens.length - 1;
    }
    return page;
  }

  void _handlePageScroll() {
    final page = _pageController.page;
    if (page == null) {
      return;
    }
    _setCurrentPage(page.round());
  }

  void _handleControllerChanged() {
    final controller = widget.controller;
    if (controller == null || !mounted) {
      return;
    }

    final step = controller.currentStep;
    if (step == _currentPage) {
      return;
    }

    setState(() => _currentPage = step);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(step);
    }
    widget.onPageChanged?.call(step);
  }

  void _setCurrentPage(int page) {
    if (page == _currentPage || page < 0 || page >= widget.screens.length) {
      return;
    }

    setState(() => _currentPage = page);

    final controller = widget.controller;
    if (controller != null && controller.currentStep != page) {
      controller.jumpTo(page);
    }

    widget.onPageChanged?.call(page);
  }

  void _goToPage(int page) {
    if (!_pageController.hasClients) {
      return;
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  /// Resolves the inherited theme with the widget theme taking precedence.
  StepsThemeData _resolveTheme(BuildContext context) {
    return const StepsThemeData()
        .merge(StepsTheme.maybeOf(context))
        .merge(widget.theme);
  }

  ButtonStyle _buttonStyle(
    StepsThemeData theme, {
    bool secondary = false,
  }) {
    if (widget.buttonStyle != null) {
      return widget.buttonStyle!;
    }
    final themed = secondary
        ? theme.secondaryButtonStyle ?? theme.primaryButtonStyle
        : theme.primaryButtonStyle;
    return themed ??
        FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        );
  }

  Color _backgroundColor(StepsThemeData theme) {
    // Keep the historical red default while still allowing a theme to replace
    // it when the widget does not explicitly choose a color.
    if (widget.backgroundColor == Colors.red) {
      return theme.backgroundColor ?? widget.backgroundColor;
    }
    return widget.backgroundColor;
  }

  Color _dotColor(StepsThemeData theme) =>
      widget.dotColor ?? theme.inactiveColor ?? Colors.white;

  Color _selectedDotColor(StepsThemeData theme) =>
      widget.selectedDotColor ?? theme.activeColor ?? Colors.black;

  double _dotSize(StepsThemeData theme, bool isActive) {
    if (isActive) {
      return widget.activeDotSize ??
          theme.activeDotSize ??
          widget.dotSize ??
          theme.dotSize ??
          8;
    }
    return widget.dotSize ?? theme.dotSize ?? 8;
  }

  double _dotSpacing(StepsThemeData theme) =>
      widget.dotSpacing ?? theme.dotSpacing ?? 10;

  @override
  Widget build(BuildContext context) {
    final theme = _resolveTheme(context);
    final isLastPage = _currentPage == widget.screens.length - 1;

    return Stack(
      key: const Key('manual-steps-stack'),
      children: [
        Positioned.fill(
          child: Container(
            key: const Key('manual-steps-items'),
            color: _backgroundColor(theme),
            child: PageView(
              controller: _pageController,
              physics: widget.physics,
              onPageChanged: _setCurrentPage,
              children: [
                for (var index = 0; index < widget.screens.length; index++)
                  widget.pageBuilder?.call(
                        context,
                        widget.screens[index],
                        index,
                      ) ??
                      widget.screens[index],
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                key: const Key('manual-steps-controls'),
                width: constraints.maxWidth,
                color: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: widget.controlsBuilder?.call(
                      context,
                      _currentPage,
                      widget.screens.length,
                      _currentPage == 0
                          ? null
                          : () => _goToPage(_currentPage - 1),
                      isLastPage ? null : () => _goToPage(_currentPage + 1),
                      !isLastPage && widget.onSkip != null
                          ? widget.onSkip
                          : null,
                      isLastPage ? widget.onExit ?? () {} : null,
                    ) ??
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Wrap(
                              spacing: _dotSpacing(theme),
                              runSpacing: 6,
                              children: [
                                for (var index = 0;
                                    index < widget.screens.length;
                                    index++)
                                  _buildDot(context, theme, index),
                              ],
                            ),
                          ),
                        ),
                        if (!isLastPage && widget.onSkip != null) ...[
                          Semantics(
                            label: 'Skip steps',
                            button: true,
                            child: TextButton(
                              key: const Key('manual-steps-skip'),
                              style: theme.textButtonStyle,
                              onPressed: widget.onSkip,
                              child: widget.skipText ?? const Text('Skip'),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        _buildPreviousButton(theme),
                        const SizedBox(width: 10),
                        if (isLastPage)
                          Semantics(
                            label: 'Exit steps',
                            button: true,
                            child: FilledButton(
                              key: const Key('manual-steps-exit'),
                              style: _buttonStyle(theme),
                              onPressed: widget.onExit ?? () {},
                              child: widget.exitText,
                            ),
                          )
                        else
                          Semantics(
                            label: 'Next step',
                            button: true,
                            child: IconButton.filled(
                              key: const Key('manual-steps-next'),
                              style: _buttonStyle(theme),
                              icon: widget.nextIcon ??
                                  const Icon(Icons.chevron_right),
                              onPressed: () => _goToPage(_currentPage + 1),
                            ),
                          ),
                      ],
                    ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDot(BuildContext context, StepsThemeData theme, int index) {
    final isActive = _currentPage == index;
    final onTap = widget.allowDotTap ? () => _goToPage(index) : null;

    if (widget.dotBuilder != null) {
      return KeyedSubtree(
        key: Key('manual-steps-dot-$index'),
        child: widget.dotBuilder!(context, index, isActive, onTap),
      );
    }

    final size = _dotSize(theme, isActive);

    return Semantics(
      label: 'Step ${index + 1} of ${widget.screens.length}',
      selected: isActive,
      button: widget.allowDotTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: Key('manual-steps-dot-$index'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isActive ? _selectedDotColor(theme) : _dotColor(theme),
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousButton(StepsThemeData theme) {
    final isFirstPage = _currentPage == 0;

    return Semantics(
      label: 'Previous step',
      button: true,
      enabled: !isFirstPage,
      child: Opacity(
        opacity: isFirstPage ? 0.3 : 1,
        child: IconButton.filled(
          key: const Key('manual-steps-previous'),
          style: _buttonStyle(theme, secondary: true),
          icon: widget.previousIcon ?? const Icon(Icons.chevron_left),
          onPressed: isFirstPage ? null : () => _goToPage(_currentPage - 1),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/steps_controller.dart';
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

  ButtonStyle _buttonStyle() {
    return widget.buttonStyle ??
        FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        );
  }

  Color _dotColor() => widget.dotColor ?? Colors.white;

  Color _selectedDotColor() => widget.selectedDotColor ?? Colors.black;

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == widget.screens.length - 1;

    return Stack(
      key: const Key('manual-steps-stack'),
      children: [
        Positioned.fill(
          child: Container(
            key: const Key('manual-steps-items'),
            color: widget.backgroundColor,
            child: PageView(
              controller: _pageController,
              onPageChanged: _setCurrentPage,
              children: widget.screens,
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
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            for (
                              var index = 0;
                              index < widget.screens.length;
                              index++
                            )
                              _buildDot(index),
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
                          onPressed: widget.onSkip,
                          child: widget.skipText ?? const Text('Skip'),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    _buildPreviousButton(),
                    const SizedBox(width: 10),
                    if (isLastPage)
                      Semantics(
                        label: 'Exit steps',
                        button: true,
                        child: FilledButton(
                          key: const Key('manual-steps-exit'),
                          style: _buttonStyle(),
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
                          style: _buttonStyle(),
                          icon: const Icon(Icons.chevron_right),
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

  Widget _buildDot(int index) {
    final isActive = _currentPage == index;

    return Semantics(
      label: 'Step ${index + 1} of ${widget.screens.length}',
      selected: isActive,
      button: widget.allowDotTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.allowDotTap ? () => _goToPage(index) : null,
        child: Container(
          key: Key('manual-steps-dot-$index'),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? _selectedDotColor() : _dotColor(),
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousButton() {
    final isFirstPage = _currentPage == 0;

    return Semantics(
      label: 'Previous step',
      button: true,
      enabled: !isFirstPage,
      child: Opacity(
        opacity: isFirstPage ? 0.3 : 1,
        child: IconButton.filled(
          key: const Key('manual-steps-previous'),
          style: _buttonStyle(),
          icon: const Icon(Icons.chevron_left),
          onPressed: isFirstPage
              ? null
              : () => _goToPage(_currentPage - 1),
        ),
      ),
    );
  }
}

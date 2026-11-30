import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import 'uno_card_widget.dart';

/// Reference-faithful interactive hand widget:
/// - Single tap on a card plays it (with press-down lift & release commit).
/// - Tapping an unplayable card on your turn gives crisp horizontal shake
///   feedback alongside engine rejection.
/// - Horizontal drag scrolls large hands cleanly without accidental play.
/// - Upward swipe also plays a card safely; no separate PLAY button.
class HumanHandWidget extends StatefulWidget {
  const HumanHandWidget({
    super.key,
    required this.cards,
    required this.selectedCardId,
    required this.playableCardIds,
    required this.isHumanTurn,
    required this.animationsEnabled,
    required this.onSelectCard,
    required this.onPlayCard,
    this.highlightedCardId,
  });

  final List<UnoCard> cards;
  final String? selectedCardId;
  final Set<String> playableCardIds;
  final bool isHumanTurn;
  final bool animationsEnabled;
  final ValueChanged<String?> onSelectCard;
  final ValueChanged<String> onPlayCard;
  final String? highlightedCardId;

  @override
  State<HumanHandWidget> createState() => _HumanHandWidgetState();
}

class _HumanHandWidgetState extends State<HumanHandWidget>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _shakeController;
  String? _pressedCardId;
  String? _shakingCardId;
  double _verticalDragDelta = 0.0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _shakingCardId = null);
        }
      });
  }

  @override
  void didUpdateWidget(covariant HumanHandWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightedCardId != null &&
        widget.highlightedCardId != oldWidget.highlightedCardId) {
      final idx = widget.cards.indexWhere(
        (c) => c.id == widget.highlightedCardId,
      );
      if (idx != -1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scrollController.hasClients) return;
          final pos = _scrollController.position;
          if (pos.maxScrollExtent <= 0 || widget.cards.length <= 1) return;
          final fraction = idx / (widget.cards.length - 1);
          final target = (pos.maxScrollExtent * fraction).clamp(
            0.0,
            pos.maxScrollExtent,
          );
          if (widget.animationsEnabled) {
            _scrollController.animateTo(
              target,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            );
          } else {
            _scrollController.jumpTo(target);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _triggerInvalidShake(String cardId) {
    if (!widget.animationsEnabled) return;
    setState(() => _shakingCardId = cardId);
    _shakeController.forward(from: 0.0);
  }

  void _handleCardAttempt(UnoCard card) {
    if (!widget.isHumanTurn) {
      widget.onSelectCard(card.id);
      return;
    }
    if (!widget.playableCardIds.contains(card.id)) {
      _triggerInvalidShake(card.id);
    }
    widget.onPlayCard(card.id);
  }

  void _selectCardAtHorizontalPosition({
    required double localDx,
    required double cardWidth,
    required double step,
  }) {
    if (widget.cards.isEmpty) return;
    final idx = (localDx / step).floor().clamp(0, widget.cards.length - 1);
    final targetId = widget.cards[idx].id;
    if (widget.selectedCardId != targetId) {
      widget.onSelectCard(targetId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const SizedBox(
        height: 96,
        child: Center(
          child: Text(
            'Hand empty',
            style: TextStyle(
              color: Colors.white54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 128.0;
        final cardHeight = (maxHeight - 22.0).clamp(70.0, 118.0);
        final cardWidth = cardHeight * 0.68;
        const liftOffset = 14.0;
        final availableWidth = constraints.maxWidth;

        final n = widget.cards.length;
        final maxStep = cardWidth * 0.88;
        final minStep = cardWidth * 0.50;
        final idealStep = n <= 1
            ? cardWidth
            : ((availableWidth - cardWidth - 16) / (n - 1)).clamp(
                minStep,
                maxStep,
              );

        final totalWidth = cardWidth + (n - 1) * idealStep;
        final needsScroll = totalWidth > availableWidth - 8;

        Widget buildCardStack() {
          return SizedBox(
            width: math.max(totalWidth, cardWidth),
            height: cardHeight + liftOffset + 4,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < n; i++)
                  _buildHandCard(
                    card: widget.cards[i],
                    index: i,
                    step: idealStep,
                    cardWidth: cardWidth,
                    cardHeight: cardHeight,
                    liftOffset: liftOffset,
                  ),
              ],
            ),
          );
        }

        if (needsScroll) {
          return SizedBox(
            height: cardHeight + liftOffset + 6,
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Listener(
                onPointerMove: (event) {
                  if (event.delta.dx.abs() > event.delta.dy.abs() * 1.2) {
                    if (_pressedCardId != null) {
                      setState(() => _pressedCardId = null);
                    }
                    _selectCardAtHorizontalPosition(
                      localDx: event.localPosition.dx,
                      cardWidth: cardWidth,
                      step: idealStep,
                    );
                  }
                },
                child: buildCardStack(),
              ),
            ),
          );
        }

        return SizedBox(
          height: cardHeight + liftOffset + 6,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (details) {
                if (_pressedCardId != null) {
                  setState(() => _pressedCardId = null);
                }
                _selectCardAtHorizontalPosition(
                  localDx: details.localPosition.dx,
                  cardWidth: cardWidth,
                  step: idealStep,
                );
              },
              onHorizontalDragUpdate: (details) {
                _selectCardAtHorizontalPosition(
                  localDx: details.localPosition.dx,
                  cardWidth: cardWidth,
                  step: idealStep,
                );
              },
              child: buildCardStack(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandCard({
    required UnoCard card,
    required int index,
    required double step,
    required double cardWidth,
    required double cardHeight,
    required double liftOffset,
  }) {
    final isSelected = widget.selectedCardId == card.id;
    final isPressed = _pressedCardId == card.id;
    final isPlayable = widget.playableCardIds.contains(card.id);
    final isNewDrawHighlight = widget.highlightedCardId == card.id;
    final duration = widget.animationsEnabled
        ? const Duration(milliseconds: 140)
        : Duration.zero;

    final topOffset = (isPressed || isSelected)
        ? 0.0
        : (widget.isHumanTurn && isPlayable ? liftOffset - 5.0 : liftOffset);

    Widget cardBody = DecoratedBox(
      decoration: isNewDrawHighlight
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(cardWidth * 0.18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xAA26C6DA),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            )
          : const BoxDecoration(),
      child: AnimatedScale(
        scale: isPressed ? 1.05 : 1.0,
        duration: widget.animationsEnabled
            ? const Duration(milliseconds: 90)
            : Duration.zero,
        child: UnoCardWidget(
          card: card,
          width: cardWidth,
          height: cardHeight,
          isSelected: isPressed || isSelected,
          isPlayable: isPlayable,
          dimWhenUnplayable: widget.isHumanTurn,
        ),
      ),
    );

    if (_shakingCardId == card.id) {
      cardBody = AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final dx =
              math.sin(_shakeController.value * math.pi * 4) *
              6.0 *
              (1.0 - _shakeController.value);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: cardBody,
      );
    }

    return AnimatedPositioned(
      key: ValueKey('hand_card_${card.id}'),
      duration: duration,
      curve: Curves.easeOutCubic,
      left: index * step,
      top: topOffset,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (mounted) setState(() => _pressedCardId = card.id);
        },
        onTapUp: (_) {
          if (mounted) setState(() => _pressedCardId = null);
        },
        onTapCancel: () {
          if (mounted) setState(() => _pressedCardId = null);
        },
        onTap: () => _handleCardAttempt(card),
        onVerticalDragStart: (_) {
          _verticalDragDelta = 0.0;
        },
        onVerticalDragUpdate: (details) {
          _verticalDragDelta += details.delta.dy;
        },
        onVerticalDragEnd: (details) {
          final velocityY = details.primaryVelocity ?? 0.0;
          final isUpwardSwipe =
              _verticalDragDelta <= -24.0 || velocityY <= -280.0;
          if (isUpwardSwipe) {
            _handleCardAttempt(card);
          }
          _verticalDragDelta = 0.0;
        },
        child: cardBody,
      ),
    );
  }
}

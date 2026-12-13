
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/constants/app_colors.dart';

// Remembers if the text is expanded (starts as false).
class _ExpandCubit extends Cubit<bool> {
  _ExpandCubit() : super(false);

  void toggle() => emit(!state);
}

// Shows a shortened text with a Read More option when needed.
class ExpandableText extends StatelessWidget {
  final String text;
  final int collapsedLines;

  const ExpandableText({
    super.key,
    required this.text,
    this.collapsedLines = 6,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? AppColors.mutedText : LightColors.mutedText;

    final buttonBackground =
        isDark ? AppColors.quaternary : LightColors.inputSurface;

    final borderColor =
        isDark ? AppColors.border : LightColors.border;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final textStyle = TextStyle(
      color: textColor,
      fontSize: 16,
      height: 1.7,
    );

    return BlocProvider(
      create: (_) => _ExpandCubit(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: textStyle),
            maxLines: collapsedLines,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);

          final overflows = painter.didExceedMaxLines;

          return BlocBuilder<_ExpandCubit, bool>(
            builder: (context, expanded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: Text(
                      text,
                      style: textStyle,
                      maxLines: expanded ? null : collapsedLines,
                      overflow: expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                  ),
                  if (overflows) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () =>
                          context.read<_ExpandCubit>().toggle(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: buttonBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              expanded ? 'Show Less' : 'Read More',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: primaryColor,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

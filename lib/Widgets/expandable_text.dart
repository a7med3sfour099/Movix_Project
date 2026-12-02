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

  const ExpandableText({super.key, required this.text, this.collapsedLines = 6});

  static const _style = TextStyle(
    color: AppColors.mutedText,
    fontSize: 16,
    height: 1.7,
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _ExpandCubit(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: _style),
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
                      style: _style,
                      maxLines: expanded ? null : collapsedLines,
                      overflow:
                      expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    ),
                  ),
                  if (overflows) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => context.read<_ExpandCubit>().toggle(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.quaternary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              expanded ? 'Show Less' : 'Read More',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              expanded ? Icons.expand_less : Icons.expand_more,
                              color: AppColors.primary,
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
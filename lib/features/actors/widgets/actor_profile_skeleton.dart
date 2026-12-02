import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/widgets/stat_boxes.dart';

class ActorProfileSkeleton extends StatelessWidget {
  const ActorProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: 440,
            width: double.infinity,
            child: ColoredBox(
              color: AppColors.quaternary,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('Popularity 100.0'),
                      SizedBox(height: 8),
                      Text(
                        'Actor Name',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: StatBoxes(
              stats: const [
                ('Age', '35 Years'),
                ('Born', 'January 01, 1990'),
                ('Birthplace', 'Los Angeles, California'),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [Text('About'), Text('Movies'), Text('TV Shows')],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Biography', style: TextStyle(fontSize: 20)),
                SizedBox(height: 12),
                Text(
                  'This is a sample biography text for the actor profile loading skeleton. '
                  'It contains multiple lines to represent the actual content.',
                ),
                SizedBox(height: 12),
                Text(
                  'Additional information about the actor and their career.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

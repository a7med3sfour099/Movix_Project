import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import 'package:movixapp/features/auth/widgets/custom_auth_appbar.dart';
import 'package:movixapp/features/auth/widgets/custom_snackbar.dart';
import 'package:movixapp/features/profile/cubit/edit_profile_cubit.dart';
import 'package:movixapp/features/profile/cubit/edit_profile_state.dart';
import 'package:movixapp/features/profile/cubit/profile_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key, this.firebaseAuth, this.cubit});

  final FirebaseAuth? firebaseAuth;
  final EditProfileCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final user = (firebaseAuth ?? FirebaseAuth.instance).currentUser;
    final nameController = TextEditingController(text: user?.displayName ?? '');

    final provider = cubit == null
        ? BlocProvider<EditProfileCubit>(
            create: (_) => EditProfileCubit(),
            child: _editProfileScaffold(context, user, nameController),
          )
        : BlocProvider<EditProfileCubit>.value(
            value: cubit!,
            child: _editProfileScaffold(context, user, nameController),
          );

    return provider;
  }

  Widget _editProfileScaffold(
    BuildContext context,
    User? user,
    TextEditingController nameController,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CustomAppbar(
        title: l10n.editProfile,
        back: true,
        onPressed: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Builder(
            builder: (context) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Gap(10),

                  // Avatar with camera badge
                  Center(
                    child: BlocBuilder<EditProfileCubit, EditProfileState>(
                      builder: (context, state) {
                        return InkWell(
                          onTap: () async {
                            await context
                                .read<EditProfileCubit>()
                                .changeImage();

                            if (context.mounted) {
                              context.read<ProfileCubit>().loadImage();
                            }
                          },
                          customBorder: const CircleBorder(),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 124,
                                height: 124,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.primary.withValues(alpha: 0.09),
                                ),
                              ),
                              Container(
                                width: 114,
                                height: 114,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.primary,
                                ),
                              ),
                              Container(
                                width: 109,
                                height: 109,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.surface,
                                ),
                              ),
                              Container(
                                width: 106,
                                height: 106,
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                child: ClipOval(
                                  child: state.imagePath.isEmpty
                                      ? Icon(
                                          Icons.person,
                                          color: colors.primary,
                                          size: 70,
                                        )
                                      : Image.file(
                                          File(state.imagePath),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              PositionedDirectional(
                                bottom: 5,
                                end: 5,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.surfaceContainer,
                                    border: Border.all(
                                      color: colors.primary,
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(
                                    Symbols.photo_camera,
                                    size: 18,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const Gap(32),

                  // Name Field
                  CustomTextfield(
                    textFieldName: l10n.name,
                    hint: 'Enter your name',
                    isPass: false,
                    controller: nameController,
                    icon: Icons.person_outline_rounded,
                  ),

                  const Gap(20),

                  // Email Information
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.mail_outline_rounded,
                          color: colors.onSurfaceVariant,
                          size: 22,
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: l10n.emailAddress,
                                size: 14,
                                weight: FontWeight.w500,
                                color: colors.onSurfaceVariant,
                              ),
                              const Gap(4),
                              CustomText(
                                text: user?.email ?? l10n.noEmail,
                                size: 15,
                                weight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                            ],
                          ),
                        ),
                        if (user?.emailVerified ?? false)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.verified,
                                  size: 14,
                                  fill: 1,
                                  color: colors.onSecondaryContainer,
                                ),
                                const Gap(4),
                                CustomText(
                                  text: l10n.verified,
                                  size: 11,
                                  weight: FontWeight.w600,
                                  color: colors.onSecondaryContainer,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const Gap(40),

                  // Save Changes Button
                  BlocBuilder<EditProfileCubit, EditProfileState>(
                    builder: (context, state) {
                      return CustomElevatedbutton(
                        text: l10n.saveChanges,
                        backgroundColor: colors.primary,
                        onPressed: state.isLoading
                            ? null
                            : () {
                                context.read<EditProfileCubit>().saveProfile(
                                  nameController.text,
                                  onSuccess: () {
                                    context.read<ProfileCubit>().loadImage();

                                    showCustomSnackBar(
                                      context,
                                      message: l10n.profileUpdatedSuccessfully,
                                    );

                                    Navigator.maybePop(context);
                                  },
                                  onError: (err) {
                                    showCustomSnackBar(
                                      context,
                                      message: err,
                                      isError: true,
                                    );
                                  },
                                );
                              },
                        child: state.isLoading
                            ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: colors.onPrimary,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: colors.onPrimary,
                                  ),
                                  const Gap(8),
                                  CustomText(
                                    text: l10n.saveChanges,
                                    size: 16,
                                    weight: FontWeight.w700,
                                    color: colors.onPrimary,
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../state/rider_controller.dart';
import '../widgets/rider_widgets.dart';

/// Last check before sending the application. Submitting returns to the
/// rider home, which then shows the review queue.
class ReviewApplicationScreen extends StatefulWidget {
  const ReviewApplicationScreen({super.key});

  @override
  State<ReviewApplicationScreen> createState() =>
      _ReviewApplicationScreenState();
}

class _ReviewApplicationScreenState extends State<ReviewApplicationScreen> {
  bool _confirmed = false;

  void _submit() {
    // TODO: Send the application to the verification API.
    RiderScope.read(context).submit();
    Navigator.of(context).pop();
  }

  void _saveDraft() {
    AppToast.show(
      context,
      'Draft saved. You can submit it later.',
      type: ToastType.success,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final profile = rider.profile;
    // Documents are changed back on Upload documents.
    void editDocuments() => Navigator.of(context).pop();
    void editDetails() => AppToast.show(
      context,
      'Editing your details is coming soon',
      type: ToastType.info,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RiderHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 16, bottom: 12),
                  children: [
                    const RiderTitle(
                      'Review your application',
                      'Make sure everything is correct before sending it for '
                          'review.',
                    ),
                    const SizedBox(height: 20),
                    _Section(
                      title: profile.fullName,
                      rows: [
                        _Row(
                          'Personal details',
                          'Full legal name, as on your ID',
                          onEdit: editDetails,
                        ),
                        _Row(
                          'Phone & email',
                          '${profile.internationalPhone} · ${profile.email}',
                          onEdit: editDetails,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Section(
                      title: 'Verification checklist',
                      rows: [
                        for (final document in RiderDocument.values)
                          _Row(
                            document.checklistName,
                            'Front and back uploaded',
                            onEdit: editDocuments,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      checked: _confirmed,
                      child: InkWell(
                        onTap: () => setState(() => _confirmed = !_confirmed),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: Checkbox(
                                  value: _confirmed,
                                  onChanged: (value) => setState(
                                    () => _confirmed = value ?? false,
                                  ),
                                  activeColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.textHint,
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'These details and documents are mine and '
                                  'accurate.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const RiderNote(
                      icon: Icons.info_outline,
                      title: 'What happens next',
                      message:
                          'Our team checks your application. We’ll let you '
                          'know when it’s approved or if a document needs '
                          'attention.',
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                label: 'Submit rider application',
                onPressed: _confirmed ? _submit : null,
              ),
              const SizedBox(height: 10),
              SecondaryButton(label: 'Save draft', onPressed: _saveDraft),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {required this.onEdit});

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            visualDensity: VisualDensity.compact,
          ),
          child: Text(
            'Edit',
            semanticsLabel: 'Edit $label',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

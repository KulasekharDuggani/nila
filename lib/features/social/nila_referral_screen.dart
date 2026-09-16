import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme/nila_colors.dart';
import '../../app/theme/nila_spacing.dart';
import '../../app/theme/nila_text_style.dart';
import 'models/nila_referral.dart';
import 'services/nila_referral_service.dart';
import 'package:share_plus/share_plus.dart';

class NilaReferralScreen extends StatefulWidget {
  const NilaReferralScreen({super.key});

  @override
  State<NilaReferralScreen> createState() =>
      _NilaReferralScreenState();
}

class _NilaReferralScreenState
    extends State<NilaReferralScreen> {
  final NilaReferralService _service =
      NilaReferralService();

  NilaReferral? _referral;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReferral();
  }

  Future<void> _loadReferral() async {
    final referral =
        await _service.getOrCreateReferral();

    if (!mounted) {
      return;
    }

    setState(() {
      _referral = referral;
      _isLoading = false;
    });
  }

  Future<void> _copyReferralLink() async {
    final referral = _referral;

    if (referral == null) {
      return;
    }

    await Clipboard.setData(
      ClipboardData(
        text: referral.referralLink,
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Referral link copied',
        ),
      ),
    );
  }

  Future<void> _copyReferralCode() async {
    final referral = _referral;

    if (referral == null) {
      return;
    }

    await Clipboard.setData(
      ClipboardData(
        text: referral.referralCode,
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Referral code copied',
        ),
      ),
    );
  }

  Future<void> _shareReferral() async {
    final referral = _referral;
    if (referral == null) return;

    await SharePlus.instance.share(
      ShareParams(
        text:
            'Join me on NILA.\n\n'
            '${referral.referralLink}',
        subject: 'Join NILA',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NilaColors.background,
      appBar: AppBar(
        title: const Text('Refer & Invite'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _referral == null
              ? const Center(
                  child: Text(
                    'Unable to load referral',
                    style: NilaTextStyles.body,
                  ),
                )
              : ListView(
                  physics:
                      const BouncingScrollPhysics(
                    parent:
                        AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    NilaSpacing.md,
                    NilaSpacing.md,
                    NilaSpacing.md,
                    100,
                  ),
                  children: [
                    const Text(
                      'Invite people to join NILA.',
                      style:
                          NilaTextStyles.greeting,
                    ),

                    const SizedBox(
                      height: NilaSpacing.sm,
                    ),

                    const Text(
                      'Share your referral code or QR '
                      'code with someone you want to '
                      'invite.',
                      style: NilaTextStyles.body,
                    ),

                    const SizedBox(
                      height: NilaSpacing.xl,
                    ),

                    _QrCard(
                      referralLink:
                          _referral!.referralLink,
                    ),

                    const SizedBox(
                      height: NilaSpacing.lg,
                    ),

                    _ReferralCodeCard(
                      referralCode:
                          _referral!.referralCode,
                      onCopy: _copyReferralCode,
                    ),

                    const SizedBox(
                      height: NilaSpacing.md,
                    ),

                    _ReferralLinkCard(
                      referralLink:
                          _referral!.referralLink,
                      onCopy: _copyReferralLink,
                    ),

                    const SizedBox(
                      height: NilaSpacing.lg,
                    ),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _shareReferral,
                        icon: const Icon(
                          Icons.share_outlined,
                        ),
                        label: const Text(
                          'Share Referral',
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _QrCard extends StatelessWidget {
  final String referralLink;

  const _QrCard({
    required this.referralLink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Column(
        children: [
          QrImageView(
            data: referralLink,
            size: 220,
            backgroundColor: Colors.white,
          ),

          const SizedBox(
            height: NilaSpacing.md,
          ),

          const Text(
            'Scan to join NILA',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralCodeCard extends StatelessWidget {
  final String referralCode;
  final VoidCallback onCopy;

  const _ReferralCodeCard({
    required this.referralCode,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.card_giftcard_outlined,
            color: NilaColors.blueSoft,
          ),

          const SizedBox(
            width: NilaSpacing.md,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Referral Code',
                  style:
                      NilaTextStyles.caption,
                ),

                const SizedBox(
                  height: NilaSpacing.xs,
                ),

                Text(
                  referralCode,
                  style:
                      NilaTextStyles.sectionTitle,
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: onCopy,
            tooltip: 'Copy code',
            icon: const Icon(
              Icons.copy_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralLinkCard extends StatelessWidget {
  final String referralLink;
  final VoidCallback onCopy;

  const _ReferralLinkCard({
    required this.referralLink,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        NilaSpacing.md,
      ),
      decoration: BoxDecoration(
        color: NilaColors.surface,
        borderRadius: BorderRadius.circular(
          NilaSpacing.cardRadius,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.link_outlined,
            color: NilaColors.blueSoft,
          ),

          const SizedBox(
            width: NilaSpacing.md,
          ),

          Expanded(
            child: Text(
              referralLink,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: NilaTextStyles.body,
            ),
          ),

          IconButton(
            onPressed: onCopy,
            tooltip: 'Copy link',
            icon: const Icon(
              Icons.copy_outlined,
            ),
          ),
        ],
      ),
    );
  }
}
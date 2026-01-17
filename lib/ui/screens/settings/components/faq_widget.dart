import 'package:component_library/constants/color_style.dart';
import 'package:component_library/constants/spacing_style.dart';
import 'package:component_library/constants/text_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FaqWidget extends StatefulWidget {
  const FaqWidget({super.key});

  @override
  State<FaqWidget> createState() => _FaqWidgetState();
}

class _FaqWidgetState extends State<FaqWidget> {
  final faqs = [
    {
      "question": "What is Dashreels, and what can I do with it?",
      "answer":
          "Dashreels is a short-form video content mobile app where you can discover and watch engaging shows. It also offers exclusive shows and diverse genres tailored to your preferences."
    },
    {
      "question": "Is Dashreels free to use?",
      "answer":
          "Yes, Dashreels is free to use. However, it offers in-app purchases and a VIP membership that provides unlimited access to shows ad-free."
    },
    {
      "question": "Which platforms is Dashreels available on?",
      "answer":
          "Dashreels is available on both Android and iOS devices. You can download it from the Google Play Store or the Apple App Store."
    },
    {
      "question": "Who can use Dashreels?",
      "answer":
          "Dashreels is open to everyone. However, users must be at least 13 years old to create an account and access its features, in accordance with privacy laws."
    },
    {
      "question": "What is the Dashreels VIP membership, and what does it include?",
      "answer":
          "The VIP membership gives you unlimited access to shows and allows you to watch content ad-free. It's perfect for users who want an uninterrupted experience."
    },
    {
      "question": "Does Dashreels offer content in multiple genres?",
      "answer":
          "Yes, Dashreels provides content in a variety of genres to suit diverse tastes, from entertainment and comedy to drama and lifestyle."
    },
  ];

  late List<bool> _expandedItems;

  @override
  void initState() {
    super.initState();
    _expandedItems = List.generate(faqs.length, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPopupSurface(
      child: Container(
        color: AppColor.black1,
        height: MediaQuery.sizeOf(context).height * 0.75,
        width: MediaQuery.sizeOf(context).width,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s,
                  horizontal: AppSpacing.m,
                ),
                itemCount: faqs.length,
                itemBuilder: (context, index) {
                  final faq = faqs[index];
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _expandedItems[index] = !_expandedItems[index];
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m, horizontal: AppSpacing.xs),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("${index + 1}.", style: AppText.body1),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Expanded(
                                      child: Text(faq['question'] ?? '', style: AppText.body1),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                _expandedItems[index] ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_expandedItems[index])
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.l, bottom: AppSpacing.s),
                          child: Text(
                            faq['answer'] ?? '',
                            style: AppText.body2.copyWith(
                              color: AppColor.gray2,
                            ),
                          ),
                        ),
                      const Divider(
                        color: AppColor.black2,
                        thickness: 1,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

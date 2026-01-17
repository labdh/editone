import 'package:analytics/analytics.dart';
import 'package:collection/collection.dart';
import 'package:component_library/component_library.dart';
import 'package:country_calling_code_picker/country.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../authentication.dart';

class PhoneLogin extends StatefulWidget {
  PhoneLogin({
    super.key,
    required this.state,
    required this.isPrimary,
    required this.countries,
    required this.countryCode,
  });

  final LoginState state;
  final bool isPrimary;
  final List<Country> countries;
  final String countryCode;

  @override
  State<PhoneLogin> createState() => _PhoneLoginState();
}

class _PhoneLoginState extends State<PhoneLogin> {
  final FocusNode phoneNumberFocusNode = FocusNode();

  String phoneNumber = '';
  String countryCode = '';

  @override
  void initState() {
    super.initState();

    countryCode = widget.countryCode;
  }

  bool isValidPhoneNumber(String? value) =>
      RegExp(r'(^[\+]?[(]?[0-9]{3}[)]?[-\s\.]?[0-9]{3}[-\s\.]?[0-9]{4,6}$)').hasMatch(value ?? '');

  final countriesMap = {
    'United States of America': 'US',
    'India': 'IN',
  };

  @override
  void didUpdateWidget(covariant PhoneLogin oldWidget) {
    if (oldWidget.countryCode != widget.countryCode) {
      countryCode = widget.countryCode;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('phone_number_field'),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 1,
                fit: FlexFit.loose,
                child: CountryDropDown(
                  height: 52,
                  borderRadius: const BorderRadius.all(Radius.circular(AppBorder.m)),
                  listTitle: 'Country Code',
                  searchHint: 'Enter Country Name',
                  focusedBorderColor: AppColor.baseWhite,
                  textStyle: AppText.body1,
                  menuMaxHeight: MediaQuery.sizeOf(context).height * 3 / 4,
                  hint: 'Country',
                  items: widget.countries
                      .map((e) => CountryDropDownItem(name: '${e.name} (${e.callingCode})', value: e.countryCode))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      countryCode = value ?? widget.countryCode;
                    });
                  },
                  value: countryCode,
                ),
              ),
              SizedBox(
                width: AppSpacing.xs,
              ),
              Flexible(
                flex: 3,
                fit: FlexFit.tight,
                child: SizedBox(
                  height: 52,
                  child: Column(
                    children: [
                      DashTextField(
                        key: const Key('phone_number_text_field'),
                        fillColor: AppColor.black2,
                        enableColor: AppColor.baseGray,
                        focusColor: AppColor.baseGray,
                        focusNode: phoneNumberFocusNode,
                        // isError: state.errorLoginType == LoginType.phone && (state.errorMessage ?? '').isNotEmpty,
                        textStyle: AppText.body1,
                        hint: 'Phone Number',
                        hintStyle: AppText.body2.copyWith(color: AppColor.gray1, height: 0),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          (widget.countryCode == countriesMap['United States of America'] ||
                                  widget.countryCode == countriesMap['India'])
                              ? LengthLimitingTextInputFormatter(10)
                              : LengthLimitingTextInputFormatter(12),
                        ],
                        onTapOutside: (event) {
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        onChanged: (value) {
                          // user started typing
                          if (value.isNotEmpty && phoneNumber.isEmpty) {
                            // AnalyticsService.instance?.sendEvent(AnalyticsEvents.userInput, {
                            //   AnalyticsTrackingProperties.name.name: LoginType.phone.name,
                            //   AnalyticsTrackingProperties.type.name: UserInputType.startTyping.name,
                            //   AnalyticsTrackingProperties.position.name:
                            //       widget.isBottomSheet ? LoginPosition.bottomSheet.name : LoginPosition.mainScreen.name,
                            // });
                            // user cleared the whole field
                          } else if (phoneNumber.length == 1 && value.isEmpty) {
                            // AnalyticsService.instance?.sendEvent(AnalyticsEvents.userInput, {
                            //   AnalyticsTrackingProperties.name.name: LoginType.phone.name,
                            //   AnalyticsTrackingProperties.type.name: UserInputType.clearedField.name,
                            //   AnalyticsTrackingProperties.position.name:
                            //       widget.isBottomSheet ? LoginPosition.bottomSheet.name : LoginPosition.mainScreen.name,
                            // });
                          }
                          setState(() {
                            phoneNumber = value;
                            context.read<LoginCubit>().clearError();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: AppSpacing.xs,
        ),
        Row(
          children: [
            SvgPicture.asset(
              'assets/svg/warning_icon.svg',
              package: 'authentication',
            ),
            SizedBox(
              width: AppSpacing.xxs,
            ),
            Text(
              'For U.S. phone numbers, please do not prefix with a 0',
              style: AppText.body3.copyWith(color: AppColor.gray1),
            ),
          ],
        ),
        SizedBox(
          height: AppSpacing.m,
        ),
        DashTouchable(
          onTap: () {
            if (isValidPhoneNumber(phoneNumber) && !widget.state.isLoading) {
              context.read<LoginCubit>().verifyPhoneNumber(
                    context,
                    '${widget.countries.firstWhere((element) => element.countryCode == countryCode).callingCode}$phoneNumber',
                    false,
                    (success) {},
                    isBottomSheet: true,
                    focusNode: phoneNumberFocusNode,
                  );
            }
          },
          name: AnalyticsEvent.logInInitiate,
          data: {
            AnalyticsTrackingProperties.type.name: LoginType.phone.name,
          },
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: isValidPhoneNumber(phoneNumber) && !widget.state.isLoading ? AppColor.primary : AppColor.baseGray,
              borderRadius: BorderRadius.circular(AppSpacing.s),
            ),
            child: Center(
              child: Text(
                'Login with phone number',
                style: AppText.heading3.copyWith(
                  color:
                      isValidPhoneNumber(phoneNumber) && !widget.state.isLoading ? AppColor.baseWhite : AppColor.gray1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CountryDropDown extends StatefulWidget {
  final List<CountryDropDownItem> items;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final String? hint;
  final double height;
  final double? menuMaxHeight;
  final BorderRadius? borderRadius;
  final String? listTitle;
  final Color? focusedBorderColor;
  final String? searchHint;
  final String? defaultValue;
  final TextStyle? textStyle; // Added TextStyle property

  const CountryDropDown({
    super.key,
    required this.items,
    this.height = 52,
    this.value,
    required this.onChanged,
    this.hint,
    this.borderRadius,
    this.focusedBorderColor,
    this.listTitle,
    this.searchHint,
    this.defaultValue,
    this.menuMaxHeight,
    this.textStyle, // Added TextStyle property
  });

  @override
  CountryDropDownState createState() => CountryDropDownState();
}

class CountryDropDownState extends State<CountryDropDown> {
  bool isFocused = false;

  String? splitCountryCode(String? country) {
    return country?.split('(')[1].split(')')[0];
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (value) {
        setState(() {
          isFocused = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColor.black2,
          borderRadius: widget.borderRadius,
          border: Border.all(
            width: 1,
            color: AppColor.baseGray,
          ),
        ),
        child: DashTouchable(
          onTap: () {
            showDashBottomSheet(
              context: context,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.m,
                ),
                child: DropDownItemList(
                  listTitle: widget.listTitle,
                  items: widget.items,
                  maxHeight: widget.menuMaxHeight,
                  searchHint: widget.searchHint,
                  defaultValue: widget.defaultValue,
                  onChanged: widget.onChanged,
                  textStyle: widget.textStyle, // Pass TextStyle property
                ),
              ),
            );
          },
          name: AnalyticsEvent.dashDropDown,
          child: widget.value != null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CountryFlag.fromCountryCode(
                      width: 16,
                      shape: Circle(),
                      widget.value!,
                    ),
                    Text(
                      splitCountryCode(
                              widget.items.firstWhereOrNull((element) => element.value == widget.value)?.name) ??
                          widget.hint ??
                          '',
                      style: AppText.body1, // Apply TextStyle
                    ),
                  ],
                )
              : widget.hint != null
                  ? Text(
                      widget.hint!,
                      style: widget.textStyle, // Apply TextStyle
                    )
                  : Container(),
        ),
      ),
    );
  }
}

class DropDownItemList extends StatefulWidget {
  final List<CountryDropDownItem> items;
  final double? maxHeight;
  final String? listTitle;
  final String? searchHint;
  final String? defaultValue;
  final ValueChanged<String?>? onChanged;
  final TextStyle? textStyle; // Added TextStyle property

  const DropDownItemList({
    super.key,
    required this.items,
    this.maxHeight,
    this.searchHint,
    this.listTitle,
    this.defaultValue,
    this.onChanged,
    this.textStyle, // Added TextStyle property
  });

  @override
  DropDownItemListState createState() => DropDownItemListState();
}

class DropDownItemListState extends State<DropDownItemList> {
  late TextEditingController searchController;
  List<CountryDropDownItem> filteredItems = [];

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    searchController.addListener(_onSearchChanged);
    filteredItems = widget.items;
    if (widget.defaultValue != null) {
      searchController.text = widget.defaultValue.toString();
    }
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredItems = widget.items.where((item) => item.name.toString().toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: widget.maxHeight ?? MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.listTitle != null)
            Column(
              children: [
                Text(
                  widget.listTitle!,
                  style: AppText.heading3, // Apply TextStyle
                ),
                const SizedBox(
                  height: AppSpacing.l,
                ),
              ],
            ),
          if (widget.searchHint != null)
            Column(
              children: [
                TextField(
                  autofocus: true,
                  controller: searchController,
                  decoration: InputDecoration(
                    fillColor: Colors.transparent,
                    hintText: widget.searchHint,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.l,
                ),
              ],
            ),
          Expanded(
            child: ListView(
              children: filteredItems.map((item) {
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 0.0, right: 0.0),
                  title: Text(
                    item.name,
                    style: widget.textStyle, // Apply TextStyle
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onChanged?.call(item.value);
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}

class CountryDropDownItem {
  final String name;
  final String value;

  CountryDropDownItem({
    required this.name,
    required this.value,
  });
}

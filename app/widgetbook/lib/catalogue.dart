import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel_widgetbook/components/sf_app_shell_component.dart';
import 'package:studyfuel_widgetbook/components/sf_avatar_component.dart';
import 'package:studyfuel_widgetbook/components/sf_bar_chart_component.dart';
import 'package:studyfuel_widgetbook/components/sf_bottom_action_bar_component.dart';
import 'package:studyfuel_widgetbook/components/sf_brand_logo_component.dart';
import 'package:studyfuel_widgetbook/components/sf_button_component.dart';
import 'package:studyfuel_widgetbook/components/sf_cart_line_component.dart';
import 'package:studyfuel_widgetbook/components/sf_chip_component.dart';
import 'package:studyfuel_widgetbook/components/sf_code_input_component.dart';
import 'package:studyfuel_widgetbook/components/sf_delta_component.dart';
import 'package:studyfuel_widgetbook/components/sf_empty_state_component.dart';
import 'package:studyfuel_widgetbook/components/sf_error_state_component.dart';
import 'package:studyfuel_widgetbook/components/sf_food_card_component.dart';
import 'package:studyfuel_widgetbook/components/sf_form_scaffold_component.dart';
import 'package:studyfuel_widgetbook/components/sf_hidden_by_admin_badge_component.dart';
import 'package:studyfuel_widgetbook/components/sf_hour_strip_component.dart';
import 'package:studyfuel_widgetbook/components/sf_hours_table_component.dart';
import 'package:studyfuel_widgetbook/components/sf_info_row_component.dart';
import 'package:studyfuel_widgetbook/components/sf_inline_banner_component.dart';
import 'package:studyfuel_widgetbook/components/sf_list_row_component.dart';
import 'package:studyfuel_widgetbook/components/sf_merchant_card_component.dart';
import 'package:studyfuel_widgetbook/components/sf_network_image_component.dart';
import 'package:studyfuel_widgetbook/components/sf_order_card_component.dart';
import 'package:studyfuel_widgetbook/components/sf_partner_order_card_component.dart';
import 'package:studyfuel_widgetbook/components/sf_photo_sheet_component.dart';
import 'package:studyfuel_widgetbook/components/sf_price_component.dart';
import 'package:studyfuel_widgetbook/components/sf_qr_panel_component.dart';
import 'package:studyfuel_widgetbook/components/sf_quantity_stepper_component.dart';
import 'package:studyfuel_widgetbook/components/sf_range_control_component.dart';
import 'package:studyfuel_widgetbook/components/sf_rating_badge_component.dart';
import 'package:studyfuel_widgetbook/components/sf_rating_input_component.dart';
import 'package:studyfuel_widgetbook/components/sf_rating_summary_component.dart';
import 'package:studyfuel_widgetbook/components/sf_result_sheet_component.dart';
import 'package:studyfuel_widgetbook/components/sf_review_tile_component.dart';
import 'package:studyfuel_widgetbook/components/sf_search_bar_component.dart';
import 'package:studyfuel_widgetbook/components/sf_section_header_component.dart';
import 'package:studyfuel_widgetbook/components/sf_skeleton_component.dart';
import 'package:studyfuel_widgetbook/components/sf_slot_wheel_component.dart';
import 'package:studyfuel_widgetbook/components/sf_stat_tile_component.dart';
import 'package:studyfuel_widgetbook/components/sf_status_badge_component.dart';
import 'package:studyfuel_widgetbook/components/sf_status_pill_component.dart';
import 'package:studyfuel_widgetbook/components/sf_stock_line_component.dart';
import 'package:studyfuel_widgetbook/components/sf_text_field_component.dart';
import 'package:studyfuel_widgetbook/components/sf_time_range_row_component.dart';
import 'package:studyfuel_widgetbook/foundations/foundations.dart';
import 'package:studyfuel_widgetbook/orders/order_item_rating_line_component.dart';
import 'package:studyfuel_widgetbook/orders/order_pickup_panel_component.dart';
import 'package:studyfuel_widgetbook/orders/order_status_timeline_component.dart';
import 'package:studyfuel_widgetbook/orders/review_tile_component.dart';
import 'package:studyfuel_widgetbook/support/package_asset_bundle.dart';
import 'package:widgetbook/widgetbook.dart';

/// Phone and tablet viewports. Phone first so the default matches the app.
const List<ViewportData> sfViewports = [
  ViewportData(
    name: 'Phone 360x800',
    width: 360,
    height: 800,
    pixelRatio: 1,
    platform: TargetPlatform.android,
  ),
  ViewportData(
    name: 'Tablet 840x1100',
    width: 840,
    height: 1100,
    pixelRatio: 1,
    platform: TargetPlatform.android,
  ),
];

/// Root of the catalogue. Folder, component and use-case names are chosen so
/// the derived paths are predictable: Widgetbook lower-cases a path and
/// replaces spaces with hyphens, so `Sf Button` -> `components/sf-button`
/// and `Filled Enabled` -> `components/sf-button/filled-enabled`.
class StudyfuelWidgetbook extends StatelessWidget {
  const StudyfuelWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      // The app uses package:material_ui, whose ThemeData / MaterialApp are
      // distinct types from the Flutter-SDK ones that the stock
      // Widgetbook.material and MaterialThemeAddon expect. So the app shell
      // and theme addon are wired by hand with the material_ui types.
      appBuilder: (context, child) => DefaultAssetBundle(
        bundle: PackageAssetBundle(rootBundle),
        child: MaterialApp(debugShowCheckedModeBanner: false, home: child),
      ),
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: SfTheme.light()),
            WidgetbookTheme(name: 'Dark', data: SfTheme.dark()),
            // PartnerFuel (merchant role): every component renders under both brands.
            WidgetbookTheme(
              name: 'Partner Light',
              data: SfTheme.partnerLight(),
            ),
            WidgetbookTheme(name: 'Partner Dark', data: SfTheme.partnerDark()),
          ],
          themeBuilder: (context, theme, child) => Theme(
            data: theme,
            child: ColoredBox(
              color: theme.scaffoldBackgroundColor,
              child: DefaultTextStyle(
                style: theme.textTheme.bodyMedium!,
                child: child,
              ),
            ),
          ),
        ),
        TextScaleAddon(initialScale: 1, min: 1, max: 2, divisions: 10),
        ViewportAddon(sfViewports),
      ],
      directories: [
        WidgetbookFolder(name: 'Foundations', children: foundationComponents()),
        WidgetbookFolder(
          name: 'Components',
          children: [
            sfAppShellComponent(),
            sfAvatarComponent(),
            sfBarChartComponent(),
            sfBottomActionBarComponent(),
            sfBrandLogoComponent(),
            sfButtonComponent(),
            sfCartLineComponent(),
            sfChipComponent(),
            sfCodeInputComponent(),
            sfDeltaComponent(),
            sfEmptyStateComponent(),
            sfErrorStateComponent(),
            sfFoodCardComponent(),
            sfFormScaffoldComponent(),
            sfHiddenByAdminBadgeComponent(),
            sfHourStripComponent(),
            sfHoursTableComponent(),
            sfInfoRowComponent(),
            sfInlineBannerComponent(),
            sfListRowComponent(),
            sfMerchantCardComponent(),
            sfNetworkImageComponent(),
            sfOrderCardComponent(),
            sfPartnerOrderCardComponent(),
            sfPhotoSheetComponent(),
            sfPriceComponent(),
            sfQrPanelComponent(),
            sfQuantityStepperComponent(),
            sfRangeControlComponent(),
            sfRatingBadgeComponent(),
            sfRatingInputComponent(),
            sfRatingSummaryComponent(),
            sfResultSheetComponent(),
            sfReviewTileComponent(),
            sfSearchBarComponent(),
            sfSectionHeaderComponent(),
            sfSkeletonComponent(),
            sfSlotWheelComponent(),
            sfStatTileComponent(),
            sfStatusBadgeComponent(),
            sfStatusPillComponent(),
            sfStockLineComponent(),
            sfTextFieldComponent(),
            sfTimeRangeRowComponent(),
          ],
        ),
        WidgetbookFolder(
          name: 'Orders',
          children: [
            orderItemRatingLineComponent(),
            orderPickupPanelComponent(),
            orderStatusTimelineComponent(),
            reviewTileComponent(),
          ],
        ),
      ],
    );
  }
}

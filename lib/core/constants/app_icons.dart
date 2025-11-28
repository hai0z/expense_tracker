import 'package:flutter/material.dart';

class AppIcons {
  AppIcons._();

  // Navigation
  static const IconData home = Icons.home_rounded;
  static const IconData transactions = Icons.receipt_long_rounded;
  static const IconData statistics = Icons.pie_chart_rounded;
  static const IconData budgets = Icons.account_balance_wallet_rounded;
  static const IconData settings = Icons.settings_rounded;

  // Transaction Types
  static const IconData income = Icons.arrow_downward_rounded;
  static const IconData expense = Icons.arrow_upward_rounded;
  static const IconData transfer = Icons.swap_horiz_rounded;

  // Actions
  static const IconData add = Icons.add_rounded;
  static const IconData edit = Icons.edit_rounded;
  static const IconData delete = Icons.delete_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData sort = Icons.sort_rounded;
  static const IconData more = Icons.more_vert_rounded;
  static const IconData back = Icons.arrow_back_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData check = Icons.check_rounded;

  // Categories - Expense
  static const IconData foodDrink = Icons.restaurant_rounded;
  static const IconData shopping = Icons.shopping_bag_rounded;
  static const IconData transport = Icons.directions_car_rounded;
  static const IconData entertainment = Icons.movie_rounded;
  static const IconData bills = Icons.receipt_rounded;
  static const IconData health = Icons.medical_services_rounded;
  static const IconData education = Icons.school_rounded;
  static const IconData travel = Icons.flight_rounded;
  static const IconData groceries = Icons.local_grocery_store_rounded;
  static const IconData clothing = Icons.checkroom_rounded;
  static const IconData beauty = Icons.spa_rounded;
  static const IconData sports = Icons.sports_soccer_rounded;
  static const IconData pets = Icons.pets_rounded;
  static const IconData gifts = Icons.card_giftcard_rounded;
  static const IconData subscriptions = Icons.subscriptions_rounded;

  // Categories - Income
  static const IconData salary = Icons.payments_rounded;
  static const IconData bonus = Icons.card_membership_rounded;
  static const IconData investment = Icons.trending_up_rounded;
  static const IconData freelance = Icons.work_rounded;
  static const IconData rental = Icons.home_work_rounded;
  static const IconData refund = Icons.replay_rounded;
  static const IconData selling = Icons.storefront_rounded;
  static const IconData interest = Icons.savings_rounded;
  static const IconData giftReceived = Icons.redeem_rounded;

  // Categories - More Expense
  static const IconData homeExpense = Icons.house_rounded;
  static const IconData utilities = Icons.bolt_rounded;
  static const IconData phone = Icons.phone_android_rounded;
  static const IconData insurance = Icons.security_rounded;
  static const IconData family = Icons.family_restroom_rounded;
  static const IconData pet = Icons.pets_rounded;
  static const IconData cafe = Icons.local_cafe_rounded;
  static const IconData repair = Icons.build_rounded;
  static const IconData charity = Icons.volunteer_activism_rounded;
  static const IconData gift = Icons.card_giftcard_rounded;

  // Other
  static const IconData wallet = Icons.account_balance_wallet_rounded;
  static const IconData calendar = Icons.calendar_today_rounded;
  static const IconData category = Icons.category_rounded;
  static const IconData note = Icons.note_rounded;
  static const IconData attachment = Icons.attach_file_rounded;
  static const IconData notification = Icons.notifications_rounded;
  static const IconData darkMode = Icons.dark_mode_rounded;
  static const IconData lightMode = Icons.light_mode_rounded;
  static const IconData language = Icons.language_rounded;
  static const IconData currency = Icons.attach_money_rounded;
  static const IconData backup = Icons.backup_rounded;
  static const IconData restore = Icons.restore_rounded;
  static const IconData info = Icons.info_rounded;
  static const IconData other = Icons.more_horiz_rounded;

  // Chart
  static const IconData pieChart = Icons.pie_chart_rounded;
  static const IconData barChart = Icons.bar_chart_rounded;
  static const IconData lineChart = Icons.show_chart_rounded;
  static const IconData trendUp = Icons.trending_up_rounded;
  static const IconData trendDown = Icons.trending_down_rounded;

  static const Map<String, IconData> categoryIcons = {
    // Expense
    'food_drink': foodDrink,
    'shopping': shopping,
    'transport': transport,
    'entertainment': entertainment,
    'bills': bills,
    'health': health,
    'education': education,
    'travel': travel,
    'groceries': groceries,
    'clothing': clothing,
    'beauty': beauty,
    'sports': sports,
    'pets': pets,
    'gifts': gifts,
    'subscriptions': subscriptions,
    'home': homeExpense,
    'utilities': utilities,
    'phone': phone,
    'insurance': insurance,
    'family': family,
    'pet': pet,
    'cafe': cafe,
    'repair': repair,
    'charity': charity,
    'gift': gift,
    // Income
    'salary': salary,
    'bonus': bonus,
    'investment': investment,
    'freelance': freelance,
    'rental': rental,
    'refund': refund,
    'selling': selling,
    'interest': interest,
    'gift_received': giftReceived,
    // Other
    'other': other,
  };
}

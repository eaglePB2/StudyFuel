/// Route path constants.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const verify = '/verify';
  static const forgot = '/forgot';
  static const reset = '/reset';
  static const admin = '/admin';

  static const studentPrefix = '/student';
  static const studentMenu = '/student/menu';
  static const studentOrders = '/student/orders';
  static const studentCart = '/student/cart';
  static const studentProfile = '/student/profile';
  // Pushed over the shell like order details.
  static const studentProfileEdit = '/student/profile/edit';
  static const studentProfilePassword = '/student/profile/password';
  static const studentProfileFaq = '/student/profile/faq';

  // Browse pages: top-level (pushed over the student shell, deep-linkable),
  // students only (see redirect.dart).
  static const search = '/search';
  static const merchantsPrefix = '/merchants';
  static const foodsPrefix = '/foods';
  static const merchantDetailsPattern = '/merchants/:id';
  static const foodDetailsPattern = '/foods/:id';
  static String merchantDetails(int id) => '/merchants/$id';
  static String foodDetails(int id) => '/foods/$id';
  static const foodReviewsPattern = '/foods/:id/reviews';
  static String foodReviews(int id) => '/foods/$id/reviews';

  // Order details: pushed over the shell like the pages above.
  static const orderDetailsPattern = '/student/orders/:id';
  static String orderDetails(int id) => '/student/orders/$id';

  // Checkout pages: pushed over the shell, students only.
  static const checkoutPrefix = '/checkout';
  static const checkout = '/checkout';
  static const checkoutPay = '/checkout/pay';

  static const merchantPrefix = '/merchant';
  static const merchantOrders = '/merchant/orders';
  static const merchantMenu = '/merchant/menu';
  static const merchantSales = '/merchant/sales';
  // Full review list: pushed over the shell from the Sales tab.
  static const merchantReviews = '/merchant/reviews';
  static const merchantStore = '/merchant/store';
  // Hours editor: pushed over the shell like the food form.
  static const merchantStoreHours = '/merchant/store/hours';
  static const merchantProfile = '/merchant/profile';
  // Pushed over the shell like the student profile pages.
  static const merchantProfileEdit = '/merchant/profile/edit';
  static const merchantProfilePassword = '/merchant/profile/password';
  static const merchantScan = '/merchant/scan';
  // Food form: pushed over the shell like the profile pages.
  static const merchantMenuAdd = '/merchant/menu/new';
  static const merchantMenuEditPattern = '/merchant/menu/:id/edit';
  static String merchantMenuEdit(int id) => '/merchant/menu/$id/edit';
}

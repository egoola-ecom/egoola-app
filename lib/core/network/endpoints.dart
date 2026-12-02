// Every backend path the buyer app calls, grouped by who calls it:
//   auth    sign-in and tokens
//   public  no sign-in needed
//   buyer   a signed-in buyer
// Paths only. Query names such as `?search=` stay in the repositories, next to
// the models they belong to. A path that needs an id is a function, so a
// missing id cannot build a bad address. Each path is the real address on the
// wire (under `Env.apiBaseUrl`, i.e. `/api/v1`), so searching this file for a
// path always finds it. Mirrors `egoola-web/src/lib/endpoints.ts`, minus the
// seller and admin groups (this app is buyer-only).

typedef Id = Object; // int or String

/// A resource with a list address and one address per id.
class Resource {
  const Resource(this.list);

  final String list;

  String detail(Id id) => '$list$id/';
}

class Endpoints {
  Endpoints._();

  static const auth = _Auth();
  static const public = _Public();
  static const buyer = _Buyer();
}

class _Auth {
  const _Auth();

  final String loginBuyer = '/auth/buyer/login/';
  final String refresh = '/auth/token/refresh/';
  final String registerBuyer = '/auth/buyer/register/';
}

class _Public {
  const _Public();

  final String categories = '/public/catalog/categories/';
  final Resource products = const Resource('/public/catalog/products/');
  final Resource gigs = const Resource('/public/catalog/gigs/');
  final Resource sellers = const Resource('/public/sellers/');
  final _Geography geography = const _Geography();
  final String paymentGateways = '/public/orders/payment-gateways/';
  final String banners = '/public/cms/banners/';
  final String reviews = '/public/engagement/reviews/';
}

class _Geography {
  const _Geography();

  final String countries = '/public/geography/countries/';
  final String states = '/public/geography/states/';
  final String cities = '/public/geography/cities/';
  final String thanas = '/public/geography/thanas/';
}

class _Buyer {
  const _Buyer();

  final _BuyerMe me = const _BuyerMe();
  final Resource addresses = const Resource('/buyer/addresses/');
  final Resource orders = const Resource('/buyer/orders/');
  final _BuyerJobs jobs = const _BuyerJobs();
  final Resource favourites = const Resource('/buyer/favourites/');
  final Resource reviews = const Resource('/buyer/reviews/');
  final _BuyerCart cart = const _BuyerCart();
}

class _BuyerMe {
  const _BuyerMe();

  final String root = '/buyer/me/';
  final String avatar = '/buyer/me/avatar/';
  final String changePassword = '/buyer/me/change-password/';
}

class _BuyerJobs {
  const _BuyerJobs();

  final Resource resource = const Resource('/buyer/jobs/');

  String bids(Id jobId) => '/buyer/jobs/$jobId/bids/';
  String acceptBid(Id jobId, Id bidId) => '/buyer/jobs/$jobId/bids/$bidId/accept/';
}

class _BuyerCart {
  const _BuyerCart();

  final String root = '/buyer/cart/';
  final String summary = '/buyer/cart/summary/';
  final Resource items = const Resource('/buyer/cart/items/');
}

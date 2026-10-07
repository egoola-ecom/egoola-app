/// The buyer-editable "Contact Information" block on the profile page.
///
/// Production's edit-profile form is split by role: a buyer only ever sees
/// this block (posted to `user.profile.store`); the name/avatar/password
/// fields on that same page are seller-only and don't apply here. One field
/// is a known production quirk kept for label fidelity: the input labeled
/// "Your Email Address" is actually bound to a form field named `wechat` in
/// the Blade source (a copy-paste mislabel) — harmless to a buyer since only
/// the label is user-visible, so it's modeled here as a plain `email` field.
class ContactInfo {
  const ContactInfo({
    this.facebook = '',
    this.whatsapp = '',
    this.email = '',
    this.phone = '',
    this.skype = '',
  });

  final String facebook;
  final String whatsapp;
  final String email;
  final String phone;
  final String skype;

  ContactInfo copyWith({
    String? facebook,
    String? whatsapp,
    String? email,
    String? phone,
    String? skype,
  }) {
    return ContactInfo(
      facebook: facebook ?? this.facebook,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      skype: skype ?? this.skype,
    );
  }
}

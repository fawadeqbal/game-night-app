import 'package:gn_domain/src/rooms/invite_link.dart';

/// Pages of the website that both app stores want in the app as well.
enum HelpPage {
  privacy('privacy'),
  terms('terms'),
  deleteAccount('delete-account');

  const HelpPage(this._path);

  final String _path;

  Uri get address => Uri.parse('${InviteLink.site}/$_path/');
}

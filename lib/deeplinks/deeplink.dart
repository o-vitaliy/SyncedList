const idKey = "id";

/// Host that serves the share links (Firebase Hosting site "syncedlist").
/// Android App Links and iOS Universal Links are verified against this host
/// via /.well-known/assetlinks.json and /.well-known/apple-app-site-association.
const linkHost = "syncedlist.web.app";
const linkPath = "/link";

class Deeplink {
  /// Only the list id: the name stays out of the URL, and the app reads it
  /// from Firestore once the user has joined. Links shared before this also
  /// carry `name`, which is ignored.
  static Uri createLink(String id) =>
      Uri.https(linkHost, linkPath, {idKey: id});

  static bool isListLink(Uri uri) =>
      uri.host == linkHost && uri.path == linkPath;
}

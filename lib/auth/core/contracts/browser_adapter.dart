abstract interface class BrowserAuthAdapter {
 Future<Uri> authorize(Uri authorizationUri,String redirectUri);
 Future<void> openExternal(Uri uri);
}

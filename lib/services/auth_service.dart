import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart'; // Import the new package

class AuthService {
  final supabase = Supabase.instance.client;

  // 🔴 PASTE YOUR WEB CLIENT ID HERE (Not the Android one)
  static const String webClientId = '169106492087-f8bkop3e44at4e6i3janja2ocr1usnge.apps.googleusercontent.com';

  // 1. Sign Up (Email/Password)
  Future<void> signUpUser(String email, String password) async {
    try {
      final AuthResponse res = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      if (res.user != null) {
        await supabase.from('profiles').insert({
          'id': res.user!.id,
          'email': email,
          'role': 'viewer'
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // 2. Log In (Email/Password)
  Future<void> loginUser(String email, String password) async {
    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // 3. NATIVE Google Sign In (With ADDU Restriction)
  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );
      
      // Brings up the native Android account picker
      final googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        throw 'Google Sign-In canceled by user.';
      }

      // --- ADDU MAIL RESTRICTION ---
      if (!googleUser.email.endsWith('@addu.edu.ph')) {
        await googleSignIn.signOut(); // Disconnect them immediately
        throw 'Access Denied: Only @addu.edu.ph emails are allowed.';
      }
      // -----------------------------

      // If they passed the check, get the secure tokens
      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw 'Failed to retrieve secure Google Auth tokens.';
      }

      // Pass the tokens to Supabase to log them in securely
      final AuthResponse res = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      // Save them as a 'viewer' in our profiles table if they are new
      if (res.user != null) {
        // UPSERT: Updates the row if it exists, inserts if it's a new user
        await supabase.from('profiles').upsert({
          'id': res.user!.id,
          'email': googleUser.email,
          'role': 'viewer' 
        });
      }

    } catch (e) {
      rethrow;
    }
  }

  // 4. Guest / Anonymous Sign In
  Future<void> signInAsGuest() async {
    try {
      final AuthResponse res = await supabase.auth.signInAnonymously();
      if (res.user != null) {
        await supabase.from('profiles').insert({
          'id': res.user!.id,
          'email': 'Guest User',
          'role': 'viewer'
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // 5. Log Out
  Future<void> logout() async {
    // 1. Explicitly sign out of Google to force the account picker next time
    final GoogleSignIn googleSignIn = GoogleSignIn();
    await googleSignIn.signOut();
    
    // 2. Log out of Supabase
    await supabase.auth.signOut();
  }
}
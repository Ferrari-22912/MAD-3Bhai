import 'package:flutter/foundation.dart';

/// One titled block of a legal document.
@immutable
class LegalSection {
  const LegalSection(
    this.title, {
    this.paragraphs = const [],
    this.bullets = const [],
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
}

enum LegalDocument { privacy, terms }

/// Single source of truth for the legal text shown inside the app.
///
/// The same wording is published as static pages in `web/` so Google Play can
/// link to public Privacy Policy, Terms & Conditions and Account Deletion URLs.
/// Keep both copies in sync when the text changes.
abstract final class LegalContent {
  static const appName = 'Recipe Bhai';
  static const companyName = 'Three Bhai';

  /// Replace with a monitored support address before publishing. It is also
  /// used by the public pages in `web/`.
  static const supportEmail = '64292@students.riphah.edu.pk';

  static const lastUpdated = '7 December 2026';

  static const privacyTitle = 'Privacy Policy';
  static const termsTitle = 'Terms & Conditions';

  static const privacySummary =
      'How Recipe Bhai collects, uses, shares and deletes your information.';
  static const termsSummary =
      'The rules for using Recipe Bhai, your account and the recipe and AI '
      'features.';

  static List<LegalSection> sectionsFor(LegalDocument document) =>
      switch (document) {
        LegalDocument.privacy => privacy,
        LegalDocument.terms => terms,
      };

  static String titleFor(LegalDocument document) => switch (document) {
        LegalDocument.privacy => privacyTitle,
        LegalDocument.terms => termsTitle,
      };

  static String summaryFor(LegalDocument document) => switch (document) {
        LegalDocument.privacy => privacySummary,
        LegalDocument.terms => termsSummary,
      };

  static const List<LegalSection> privacy = [
    LegalSection(
      '1. Who we are',
      paragraphs: [
        'Recipe Bhai is a recipe discovery app made by Three Bhai. It helps you turn the ingredients in your kitchen into recipe ideas, keeps a private search history for your account, and includes Chef Bhai, an AI cooking assistant.',
        'This policy applies to the Recipe Bhai mobile app and the Recipe Bhai web app. It explains what we collect, why we collect it, who processes it and how you can delete it.',
      ],
    ),
    LegalSection(
      '2. Information we collect',
      paragraphs: [
        'We only collect what the app needs to work:',
      ],
      bullets: [
        'Account details: your email address, an optional display name, and a user ID created for your account. Your password is handled by Supabase Auth, stored in hashed form, and is never visible to us.',
        'Your cooking activity: the ingredients you select, the recipe searches you make, your saved search history and the messages you send to Chef Bhai. This is linked to your account so only you can see it.',
        'Data kept on your device: your theme choice, cached recipe results (kept for 24 hours), and your sign-in session. Android cloud backup is disabled for the app.',
        'Support messages: anything you send us by email when you ask for help.',
      ],
    ),
    LegalSection(
      '3. What we do not collect',
      paragraphs: [
        'The app does not collect your precise location, contacts, camera, microphone, advertising ID or payment details, and it does not show ads. It does not ask for permissions beyond internet access.',
      ],
    ),
    LegalSection(
      '4. How we use your information',
      bullets: [
        'To create, secure and sign in to your account.',
        'To find recipes, show matched and missing ingredients, and keep your private search history.',
        'To answer your Chef Bhai chat messages.',
        'To remember your preferences, cache results for speed and keep the app reliable.',
        'To respond to support and deletion requests, and to meet legal obligations.',
      ],
    ),
    LegalSection(
      '5. Who processes your information',
      paragraphs: [
        'We do not sell your personal information. We use service providers to run the app. Depending on how the deployment is configured, they may receive limited information:',
      ],
      bullets: [
        'Supabase - authentication, database, file storage and server functions. It hosts your account, search history and chat messages.',
        'TheMealDB and Spoonacular (when configured) - recipe sources that receive the ingredient words used in a search, not your account identity.',
        'Groq - AI processing for recipe suggestions when other sources return too few results, and for Chef Bhai chat. The ingredient words or chat text you submit are sent for processing.',
        'Brevo - email delivery for account messages such as confirmation or password reset emails. It receives your email address for that purpose.',
        'Google Fonts - the app downloads its fonts from Google once and may share standard connection information such as your IP address.',
      ],
    ),
    LegalSection(
      '6. How long we keep it',
      paragraphs: [
        'Your account, history and chat messages stay until you delete them. Cached recipe results expire after 24 hours. When you delete your account, your account record, search history, chat messages and images stored in your user folder are removed. Copies may remain for a limited time in provider backups, or longer where the law requires it.',
      ],
    ),
    LegalSection(
      '7. Deleting your account and data',
      paragraphs: [
        'You are in control:',
      ],
      bullets: [
        'In the app: Settings > Delete account. Type DELETE to confirm.',
        'Web request: use the Account Deletion page on the Recipe Bhai website, or email us from the address on your account.',
        'You can also delete single history items, clear your history or chat, sign out, or clear cached recipes from Settings at any time.',
      ],
    ),
    LegalSection(
      '8. Security',
      paragraphs: [
        'Network traffic uses HTTPS. Database Row Level Security rules ensure a signed-in user can only read and change their own records, and server-side keys never ship inside the app. No system is completely secure, so please use a strong, unique password and keep it private.',
      ],
    ),
    LegalSection(
      '9. Children',
      paragraphs: [
        'Recipe Bhai is not directed to children under 13. Do not create an account if you are under the minimum age required in your country.',
      ],
    ),
    LegalSection(
      '10. Your choices and rights',
      paragraphs: [
        'You can view and delete your history and chat data, change your theme, sign out or delete your account. To access, correct or export your account data, contact us and we will help within the limits of applicable law.',
      ],
    ),
    LegalSection(
      '11. International processing',
      paragraphs: [
        'Our service providers may process information in countries other than yours. They apply the safeguards described in their own terms and privacy policies.',
      ],
    ),
    LegalSection(
      '12. Changes to this policy',
      paragraphs: [
        'We may update this policy when the app or its services change. The current version is always available in the app and on the Recipe Bhai website, with the date it was last updated. Continuing to use the app after a change means you accept the updated policy.',
      ],
    ),
    LegalSection(
      '13. Contact us',
      paragraphs: [
        'Questions, data requests or complaints? Email $supportEmail and we will get back to you.',
      ],
    ),
  ];

  static const List<LegalSection> terms = [
    LegalSection(
      '1. Accepting these terms',
      paragraphs: [
        'These Terms & Conditions govern your use of Recipe Bhai, operated by Three Bhai. By creating an account or using the app, you agree to these terms and to our Privacy Policy. If you do not agree, please do not use the app.',
      ],
    ),
    LegalSection(
      '2. Who may use the app',
      paragraphs: [
        'You must be at least 13 years old, or the minimum age at which you can consent to digital services in your country, whichever is higher. If you are under 18, use the app only with the involvement of a parent or guardian.',
      ],
    ),
    LegalSection(
      '3. Your account',
      bullets: [
        'Provide an email address you own and keep your password private.',
        'You are responsible for activity that happens through your account.',
        'One person should use one account; do not share your login.',
        'Tell us promptly if you believe your account has been used without your permission.',
      ],
    ),
    LegalSection(
      '4. Acceptable use',
      paragraphs: [
        'You agree not to:',
      ],
      bullets: [
        'Use the app for anything illegal, harmful or abusive.',
        'Send content to Chef Bhai that violates the law or the rights of others.',
        'Attempt to access another user\'s account or data, probe the app\'s security, or bypass its rate limits.',
        'Reverse engineer, copy, resell or automate the app, or scrape data from it.',
        'Upload malware or interfere with the app or its servers.',
      ],
    ),
    LegalSection(
      '5. Recipes, AI output and food safety',
      paragraphs: [
        'Recipe results may come from third-party recipe sources or from AI (Groq). AI output can be incomplete or wrong. Always check ingredients yourself, especially for allergies and dietary needs, and follow safe food handling and cooking practices.',
        'Recipe Bhai provides general cooking information only. It is not medical, nutritional or professional advice. Seek a qualified professional for medical or allergy questions.',
      ],
    ),
    LegalSection(
      '6. Your content',
      paragraphs: [
        'You keep ownership of the messages you send and the ingredient lists you create. You give us a limited licence to store and process that content only to provide the app features you request, such as generating recipes and replying to your chat messages.',
      ],
    ),
    LegalSection(
      '7. Our content and intellectual property',
      paragraphs: [
        'The Recipe Bhai name, logo, design, code and original content belong to Three Bhai and are protected by intellectual-property law. Recipe text and images from third-party sources belong to their respective owners. You may not copy or redistribute our materials without permission.',
      ],
    ),
    LegalSection(
      '8. Third-party services and links',
      paragraphs: [
        'The app relies on services such as Supabase, recipe providers, Groq and email delivery. Your use of those services is also subject to their own terms and privacy policies. We are not responsible for third-party content or services.',
      ],
    ),
    LegalSection(
      '9. Availability and changes',
      paragraphs: [
        'We may add, change, pause or discontinue features at any time. The app depends on internet access and third-party services, so we cannot promise uninterrupted availability.',
      ],
    ),
    LegalSection(
      '10. Ending your access',
      paragraphs: [
        'You can stop using the app and delete your account at any time from Settings. We may suspend or close an account that breaks these terms or puts other users or the service at risk.',
      ],
    ),
    LegalSection(
      '11. Disclaimers and limitation of liability',
      paragraphs: [
        'To the maximum extent permitted by law, the app is provided "as is" and "as available" without warranties of any kind. We are not liable for indirect, incidental or consequential losses, or for losses caused by reliance on a recipe or AI answer, including any allergy or health outcome. Nothing in these terms limits rights that the law does not allow us to limit.',
      ],
    ),
    LegalSection(
      '12. Governing law',
      paragraphs: [
        'These terms are governed by the laws applicable in the country where the app operator is established, without regard to conflict-of-law rules. Mandatory consumer protections in your own country still apply.',
      ],
    ),
    LegalSection(
      '13. Changes to these terms',
      paragraphs: [
        'We may update these terms as the app changes. The current version is always available in the app and on the website with its last-updated date. Continuing to use the app after a change means you accept the new terms.',
      ],
    ),
    LegalSection(
      '14. Contact us',
      paragraphs: [
        'For questions about these terms, email $supportEmail.',
      ],
    ),
  ];
}

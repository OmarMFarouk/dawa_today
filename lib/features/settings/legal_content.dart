/// Static legal copy. Kept as data so the viewer page stays generic.
class LegalSection {
  const LegalSection(this.heading, this.body);
  final String heading;
  final String body;
}

class LegalDoc {
  const LegalDoc(this.title, this.updated, this.sections);
  final String title;
  final String updated;
  final List<LegalSection> sections;
}

const _updated = 'Last updated: 8 December 2026';

const privacyPolicy = LegalDoc('Privacy Policy', _updated, [
  LegalSection(
    'The short version',
    'Dawa Today has no accounts, no sign-up and no advertising. We do not collect your name, email, phone number or location, and the app has no analytics or tracking tools of its own.',
  ),
  LegalSection(
    'What stays on your phone',
    'Saved drugs, recently viewed drugs, search history, prescription scan history and your settings are stored only on your device. Prescription photos are read on your phone and are never uploaded. You can delete all of this at any time from Settings > Data & storage, or by uninstalling the app.',
  ),
  LegalSection(
    'What is sent over the internet',
    'To show drug information, the app sends the text you search for (or a drug number) to our drug data provider, dwaprices.com. When a drug has no photo, the drug name may be sent to a public image search to find a picture of the box. These services receive your device\'s IP address, as any website does. Text found in a prescription photo is not sent as an image; only the drug names we detect are looked up the same way as a normal search.',
  ),
  LegalSection(
    'Google ML Kit',
    'Reading barcodes and prescription text uses Google ML Kit, which runs on your device. As part of that library, Google may receive anonymous technical and usage statistics (for example performance and crash information). It does not include your photos or the text they contain. See the ML Kit terms and privacy information for details.',
  ),
  LegalSection(
    'Permissions',
    'Camera: to scan barcodes and photograph prescriptions. Photos and media: only for images you choose to scan. Internet: to load drug data. You can revoke permissions in your phone settings; the rest of the app keeps working.',
  ),
  LegalSection(
    'Children',
    'The app is a general reference tool and is not directed at children.',
  ),
  LegalSection(
    'Changes',
    'If this policy changes, the new version will appear here with a new date.',
  ),
  LegalSection(
    'Contact',
    'Questions about privacy? Reach us through barmajha.com.',
  ),
]);

const terms = LegalDoc('Terms & Conditions', _updated, [
  LegalSection(
    'Using the app',
    'By using Dawa Today you agree to these terms. The app is free and provided "as is". You may use it for personal, non-commercial reference.',
  ),
  LegalSection(
    'Information only',
    'Drug names, prices, alternatives, availability and descriptions are shown for information. They are not medical advice and do not replace a doctor or pharmacist. Never start, stop or change a medicine because of something you read here.',
  ),
  LegalSection(
    'Prices and availability',
    'Prices follow published listings and can change or differ at the pharmacy. We do not guarantee that any price, drug detail or stock status is complete, current or error-free.',
  ),
  LegalSection(
    'Prescription scanning',
    'Automatic reading of prescriptions can make mistakes, especially with handwriting. Always check the detected drugs against the original prescription with your pharmacist.',
  ),
  LegalSection(
    'Acceptable use',
    'Do not misuse the app, attempt to disrupt it, or copy its content at scale.',
  ),
  LegalSection(
    'Ownership',
    'Dawa Today is powered by barmajha.com. The app, its design and its name belong to their owners. Drug data belongs to its respective sources.',
  ),
  LegalSection(
    'Liability',
    'To the extent permitted by law, we are not liable for any loss or harm resulting from use of, or reliance on, the app.',
  ),
  LegalSection(
    'Changes',
    'We may update these terms. Continued use after an update means you accept the new version.',
  ),
]);

const disclaimer = LegalDoc('Medical disclaimer', _updated, [
  LegalSection(
    'Not a substitute for professional advice',
    'Dawa Today is a price and reference tool. It does not diagnose, treat or recommend treatment, and it cannot judge what is right for you.',
  ),
  LegalSection(
    'Talk to a professional',
    'Ask your doctor or pharmacist about dosage, interactions, allergies, pregnancy and alternatives before taking or switching any medicine. In an emergency, call your local emergency number.',
  ),
  LegalSection(
    'About alternatives',
    'Alternatives are grouped by category, not by clinical equivalence. A cheaper product is not necessarily a suitable substitute.',
  ),
]);

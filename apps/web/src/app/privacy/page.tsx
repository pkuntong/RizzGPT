export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-white">
      {/* Header */}
      <header className="bg-gradient-to-r from-purple-600 to-pink-600 py-16">
        <div className="mx-auto max-w-4xl px-6">
          <h1 className="text-4xl font-bold text-white">Privacy Policy</h1>
          <p className="mt-4 text-purple-100">Last Updated: November 14, 2025</p>
        </div>
      </header>

      {/* Content */}
      <div className="mx-auto max-w-4xl px-6 py-16">
        <div className="prose prose-lg max-w-none">
          <div className="bg-blue-50 border-l-4 border-blue-500 p-4 mb-8">
            <p className="font-semibold text-blue-900">TL;DR:</p>
            <p className="text-blue-800">We collect minimal data, never sell it, and you can delete your account anytime. We use industry-standard encryption and comply with GDPR/CCPA.</p>
          </div>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Introduction</h2>
          <p className="text-gray-700 mb-6">
            RizzGPT ("we," "our," or "us") operates the RizzGPT mobile application. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our application.
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">1. Information We Collect</h2>

          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">Personal Information</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Account Information:</strong> Email address, name (optional), password (encrypted)</li>
            <li><strong>Profile Data:</strong> Dating preferences, interests you provide for AI suggestions</li>
            <li><strong>Usage Data:</strong> App interactions, feature usage, AI request metrics, session duration</li>
            <li><strong>Success Metrics:</strong> Dating statistics you voluntarily enter (matches, dates, etc.)</li>
            <li><strong>Device Information:</strong> Device type, OS version, app version, unique device identifier</li>
            <li><strong>Analytics Data:</strong> Session recordings (anonymized), heatmaps, funnel analytics, event tracking</li>
            <li><strong>Referral Data:</strong> Referral codes shared/used, viral loop tracking</li>
          </ul>

          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">We DO NOT Collect</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>❌ Messages from your dating apps</li>
            <li>❌ Photos or images</li>
            <li>❌ Precise location data (only country-level from IP)</li>
            <li>❌ Contacts or phone numbers</li>
            <li>❌ Third-party app data</li>
            <li>❌ Credit card information (handled by Apple)</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">2. How We Use Your Information</h2>
          <p className="text-gray-700 mb-4">We use collected information to:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>✅ Provide and improve our AI-powered features</li>
            <li>✅ Track your dating success metrics</li>
            <li>✅ Calculate referral rewards and viral growth metrics</li>
            <li>✅ Send important service updates and promotional emails (you can opt-out)</li>
            <li>✅ Analyze app performance, fix bugs, and optimize user experience</li>
            <li>✅ Prevent fraud and abuse</li>
            <li>✅ Conduct A/B testing and feature experiments</li>
            <li>✅ Comply with legal obligations</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">3. Data Storage and Security</h2>
          <p className="text-gray-700 mb-4"><strong>Storage:</strong> All data is stored on secure Supabase servers (hosted on AWS) with:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>🔒 AES-256 encryption at rest</li>
            <li>🔒 TLS 1.3 encryption in transit</li>
            <li>🔒 Row-level security policies</li>
            <li>🔒 Regular security audits</li>
            <li>🔒 SOC 2 Type II certified infrastructure</li>
          </ul>
          <p className="text-gray-700 mb-4"><strong>Passwords:</strong> Never stored in plain text. We use bcrypt hashing with salt.</p>
          <p className="text-gray-700 mb-6"><strong>Data Breach Notification:</strong> In the event of a data breach affecting your personal information, we will notify you via email within 72 hours of discovery.</p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">4. Data Sharing</h2>
          <p className="text-gray-700 mb-4 font-bold">We DO NOT sell your data. Period.</p>
          <p className="text-gray-700 mb-4">We may share limited data with:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Supabase (Database):</strong> Backend infrastructure (SOC 2 Type II certified)</li>
            <li><strong>Apple:</strong> Payment processing for subscriptions</li>
            <li><strong>Groq AI:</strong> AI inference for conversation generation (does NOT store your data)</li>
            <li><strong>PostHog (Optional Analytics):</strong> Session replay and analytics (anonymized, can be disabled)</li>
            <li><strong>Law Enforcement:</strong> Only when legally required by valid court order</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">5. Your Rights (GDPR & CCPA)</h2>
          <p className="text-gray-700 mb-4">You have the right to:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>📋 <strong>Access:</strong> Request a copy of your data (delivered within 30 days)</li>
            <li>✏️ <strong>Correction:</strong> Update incorrect information</li>
            <li>🗑️ <strong>Deletion:</strong> Delete your account and all data (permanent within 30 days)</li>
            <li>🚫 <strong>Opt-out:</strong> Unsubscribe from marketing emails (link in every email)</li>
            <li>📤 <strong>Portability:</strong> Export your data in JSON format</li>
            <li>❌ <strong>Object:</strong> Object to data processing for marketing purposes</li>
            <li>🛑 <strong>Do Not Sell (CCPA):</strong> We don't sell data, but you can request confirmation</li>
          </ul>
          <p className="text-gray-700 mb-6">
            <strong>To exercise these rights:</strong> Email <a href="mailto:privacy@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">privacy@rizzgpt.dev</a> or use Settings → Account → Privacy Rights in the app.
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">6. Data Retention</h2>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Active accounts:</strong> Data retained indefinitely (until you delete your account)</li>
            <li><strong>Deleted accounts:</strong> All personal data deleted within 30 days</li>
            <li><strong>Analytics data:</strong> Anonymized after 90 days</li>
            <li><strong>Backups:</strong> Purged after 30 days</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">7. Children's Privacy</h2>
          <p className="text-gray-700 mb-6">
            <strong>RizzGPT is not intended for users under 18.</strong> We do not knowingly collect data from children. If we discover we have collected data from a child under 18, we will delete it immediately. If you are a parent and believe your child has provided us with personal information, please contact us at <a href="mailto:privacy@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">privacy@rizzgpt.dev</a>.
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">8. AI and Content Generation</h2>
          <p className="text-gray-700 mb-4">Our AI features:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>🤖 Process your inputs to generate conversation suggestions</li>
            <li>🤖 Use Groq AI (GDPR compliant, zero data retention policy)</li>
            <li>🤖 Do NOT store your dating app messages or screenshots</li>
            <li>🤖 Results are generated in real-time and not stored long-term</li>
            <li>🤖 Your inputs may be used to improve AI models (anonymized, opt-out available in Settings)</li>
          </ul>
          <p className="text-gray-700 mb-6"><strong>Important:</strong> AI-generated content is provided "as is" without guarantee of accuracy or appropriateness. Always review before using.</p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">9. Cookies and Tracking</h2>
          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">Essential (Required)</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Authentication tokens:</strong> Keep you logged in securely</li>
            <li><strong>Session cookies:</strong> Maintain app state</li>
          </ul>
          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">Analytics (Can be Disabled)</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>PostHog:</strong> Session replay, heatmaps, event tracking</li>
            <li><strong>Supabase Analytics:</strong> Database query performance</li>
            <li><strong>Device IDs:</strong> Track unique users and sessions</li>
          </ul>
          <p className="text-gray-700 mb-6"><strong>Disable Tracking:</strong> Settings → Privacy → Disable Analytics</p>
          <p className="text-gray-700 mb-6">We do NOT use third-party advertising cookies or sell your browsing data.</p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">10. Referral Program & Viral Features</h2>
          <p className="text-gray-700 mb-4">When you participate in our referral program:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>📊 We track referral link shares and redemptions</li>
            <li>📊 We calculate viral growth metrics (K-factor)</li>
            <li>📊 We attribute new users to referrers for reward distribution</li>
            <li>📊 Referral data is used for fraud detection</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">11. Beta Testing & Feedback</h2>
          <p className="text-gray-700 mb-4">As a beta tester, you acknowledge:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>🧪 We may collect additional diagnostic data for bug fixes</li>
            <li>🧪 Your feedback submissions are stored and may be shared with our team</li>
            <li>🧪 Screenshots you submit may contain personal information (review before sending)</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">12. Contact Us</h2>
          <p className="text-gray-700 mb-4">Questions about this Privacy Policy? Contact us at:</p>
          <ul className="list-none text-gray-700 mb-6 space-y-2">
            <li><strong>Privacy Inquiries:</strong> <a href="mailto:privacy@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">privacy@rizzgpt.dev</a></li>
            <li><strong>General Support:</strong> <a href="mailto:support@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">support@rizzgpt.dev</a></li>
            <li><strong>Website:</strong> <a href="https://www.rizzgpt.dev" className="text-purple-600 hover:text-purple-700">https://www.rizzgpt.dev</a></li>
          </ul>
        </div>

        {/* Back to Home */}
        <div className="mt-12 text-center">
          <a
            href="/"
            className="inline-block rounded-full bg-gradient-to-r from-purple-600 to-pink-600 px-8 py-3 font-semibold text-white hover:shadow-lg transition-all"
          >
            Back to Home
          </a>
        </div>
      </div>
    </div>
  );
}

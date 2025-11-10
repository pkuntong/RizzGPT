export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-white">
      {/* Header */}
      <header className="bg-gradient-to-r from-purple-600 to-pink-600 py-16">
        <div className="mx-auto max-w-4xl px-6">
          <h1 className="text-4xl font-bold text-white">Privacy Policy</h1>
          <p className="mt-4 text-purple-100">Last Updated: October 24, 2025</p>
        </div>
      </header>

      {/* Content */}
      <div className="mx-auto max-w-4xl px-6 py-16">
        <div className="prose prose-lg max-w-none">
          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Introduction</h2>
          <p className="text-gray-700 mb-6">
            RizzGPT ("we," "our," or "us") respects your privacy and is committed to protecting your personal information.
            This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our
            mobile application RizzGPT (the "App").
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Information We Collect</h2>

          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">Information You Provide</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Account Information:</strong> Email address, full name (when you sign up)</li>
            <li><strong>Profile Data:</strong> Photos you upload for profile optimization</li>
            <li><strong>User-Generated Content:</strong> Conversation starters, chat responses, and dating strategy inputs</li>
            <li><strong>Subscription Information:</strong> Purchase history and subscription status</li>
          </ul>

          <h3 className="text-xl font-semibold text-gray-900 mt-6 mb-3">Automatically Collected Information</h3>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Usage Data:</strong> Features used, time spent in app, interaction patterns</li>
            <li><strong>Device Information:</strong> Device type, operating system version, unique device identifiers</li>
            <li><strong>Analytics Data:</strong> App performance, crash reports, and error logs</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">How We Use Your Information</h2>
          <p className="text-gray-700 mb-4">We use the collected information to:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>Provide and maintain the App's functionality</li>
            <li>Process your subscription and manage your account</li>
            <li>Generate AI-powered dating advice and conversation suggestions</li>
            <li>Improve our services through analytics and user feedback</li>
            <li>Send important updates about your account or subscription</li>
            <li>Detect and prevent fraud or abuse</li>
            <li>Comply with legal obligations</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">AI Processing</h2>
          <p className="text-gray-700 mb-4">
            Your photos and text inputs may be processed by third-party AI services (OpenAI GPT-4, Anthropic Claude)
            to provide personalized recommendations. We:
          </p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li>Do NOT store your photos permanently on our servers</li>
            <li>Do NOT share your personal information with AI providers beyond what's necessary for processing</li>
            <li>Process data in accordance with our AI providers' privacy policies</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Data Storage and Security</h2>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Supabase:</strong> We use Supabase for secure cloud storage and authentication</li>
            <li><strong>Encryption:</strong> All data is encrypted in transit (HTTPS/TLS) and at rest</li>
            <li><strong>Photo Storage:</strong> Profile photos are stored securely and accessible only by you</li>
            <li><strong>Retention:</strong> We retain your data as long as your account is active or as needed to provide services</li>
          </ul>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Your Privacy Rights</h2>
          <p className="text-gray-700 mb-4">You have the right to:</p>
          <ul className="list-disc pl-6 text-gray-700 mb-6 space-y-2">
            <li><strong>Access:</strong> Request a copy of your personal data</li>
            <li><strong>Correction:</strong> Update or correct inaccurate information</li>
            <li><strong>Deletion:</strong> Request deletion of your account and associated data</li>
            <li><strong>Opt-Out:</strong> Disable analytics or marketing communications</li>
            <li><strong>Data Portability:</strong> Export your data in a structured format</li>
          </ul>
          <p className="text-gray-700 mb-6">
            To exercise these rights, contact us at <a href="mailto:support@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">support@rizzgpt.dev</a>
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Children's Privacy</h2>
          <p className="text-gray-700 mb-6">
            RizzGPT is not intended for users under 17 years of age. We do not knowingly collect personal information from
            children under 17. If you believe we have collected information from a child under 17, please contact us immediately.
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Changes to This Privacy Policy</h2>
          <p className="text-gray-700 mb-6">
            We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy
            Policy in the App and updating the "Last Updated" date. Your continued use of the App after changes constitutes
            acceptance of the updated policy.
          </p>

          <h2 className="text-2xl font-bold text-gray-900 mt-8 mb-4">Contact Us</h2>
          <p className="text-gray-700 mb-4">
            If you have questions about this Privacy Policy or our data practices, please contact us:
          </p>
          <ul className="list-none text-gray-700 mb-6 space-y-2">
            <li><strong>Email:</strong> <a href="mailto:support@rizzgpt.dev" className="text-purple-600 hover:text-purple-700">support@rizzgpt.dev</a></li>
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

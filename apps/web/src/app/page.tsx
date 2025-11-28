export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-600 via-pink-500 to-purple-700">
      {/* Hero Section */}
      <section className="relative overflow-hidden px-6 py-24 sm:py-32">
        <div className="mx-auto max-w-7xl">
          <div className="mx-auto max-w-2xl text-center">
            <h1 className="text-5xl font-bold tracking-tight text-white sm:text-7xl">
              RizzGPT
            </h1>
            <p className="mt-6 text-2xl font-semibold text-purple-100">
              Your AI Dating Coach
            </p>
            <p className="mt-6 text-lg leading-8 text-purple-50">
              Master the art of modern dating with AI-powered conversation starters,
              profile optimization, and personalized coaching. Transform your matches
              into meaningful connections.
            </p>
            <div className="mt-10 flex items-center justify-center gap-6">
              <a
                href="https://apps.apple.com/us/app/rizzgpt/id6754542069"
                target="_blank"
                rel="noopener noreferrer"
                className="rounded-full bg-white px-8 py-4 text-lg font-semibold text-purple-600 shadow-lg hover:bg-purple-50 transition-all hover:scale-105"
              >
                Download on App Store
              </a>
              <a
                href="#features"
                className="rounded-full border-2 border-white px-8 py-4 text-lg font-semibold text-white hover:bg-white/10 transition-all"
              >
                Learn More
              </a>
            </div>
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section id="features" className="bg-white py-24 sm:py-32">
        <div className="mx-auto max-w-7xl px-6 lg:px-8">
          <div className="mx-auto max-w-2xl text-center">
            <h2 className="text-3xl font-bold tracking-tight text-gray-900 sm:text-4xl">
              Everything you need to succeed
            </h2>
            <p className="mt-6 text-lg leading-8 text-gray-600">
              AI-powered features designed to help you stand out and connect authentically
            </p>
          </div>
          <div className="mx-auto mt-16 max-w-7xl">
            <div className="grid grid-cols-1 gap-8 sm:grid-cols-2 lg:grid-cols-4">
              {/* Feature 1 */}
              <div className="rounded-2xl bg-gradient-to-br from-purple-50 to-pink-50 p-8 hover:shadow-xl transition-shadow">
                <div className="text-4xl mb-4">💬</div>
                <h3 className="text-xl font-semibold text-gray-900 mb-2">
                  Conversation Starters
                </h3>
                <p className="text-gray-600">
                  Generate personalized opening lines that actually get responses
                </p>
              </div>

              {/* Feature 2 */}
              <div className="rounded-2xl bg-gradient-to-br from-purple-50 to-pink-50 p-8 hover:shadow-xl transition-shadow">
                <div className="text-4xl mb-4">👤</div>
                <h3 className="text-xl font-semibold text-gray-900 mb-2">
                  Profile Optimizer
                </h3>
                <p className="text-gray-600">
                  AI-powered feedback to make your profile irresistible
                </p>
              </div>

              {/* Feature 3 */}
              <div className="rounded-2xl bg-gradient-to-br from-purple-50 to-pink-50 p-8 hover:shadow-xl transition-shadow">
                <div className="text-4xl mb-4">🎯</div>
                <h3 className="text-xl font-semibold text-gray-900 mb-2">
                  Chat Assistant
                </h3>
                <p className="text-gray-600">
                  Smart response suggestions for any conversation
                </p>
              </div>

              {/* Feature 4 */}
              <div className="rounded-2xl bg-gradient-to-br from-purple-50 to-pink-50 p-8 hover:shadow-xl transition-shadow">
                <div className="text-4xl mb-4">📊</div>
                <h3 className="text-xl font-semibold text-gray-900 mb-2">
                  Dating Strategy
                </h3>
                <p className="text-gray-600">
                  Personalized coaching based on your unique goals
                </p>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Pricing Section */}
      <section className="bg-gradient-to-br from-purple-600 to-pink-600 py-24">
        <div className="mx-auto max-w-7xl px-6 lg:px-8">
          <div className="mx-auto max-w-2xl text-center text-white">
            <h2 className="text-3xl font-bold tracking-tight sm:text-4xl">
              Simple, transparent pricing
            </h2>
            <p className="mt-6 text-lg leading-8 text-purple-100">
              Start free, upgrade when you're ready for unlimited access
            </p>
          </div>
          <div className="mx-auto mt-16 grid max-w-5xl grid-cols-1 gap-8 lg:grid-cols-2">
            {/* Free Tier */}
            <div className="rounded-3xl bg-white p-8 shadow-2xl">
              <h3 className="text-2xl font-bold text-gray-900">Free</h3>
              <p className="mt-4 text-gray-600">Perfect for getting started</p>
              <p className="mt-6 flex items-baseline gap-1">
                <span className="text-5xl font-bold text-gray-900">$0</span>
                <span className="text-gray-600">/month</span>
              </p>
              <ul className="mt-8 space-y-3">
                <li className="flex gap-3">
                  <span className="text-purple-600">✓</span>
                  <span className="text-gray-600">3 conversation starters per session</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-purple-600">✓</span>
                  <span className="text-gray-600">Basic profile analysis</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-purple-600">✓</span>
                  <span className="text-gray-600">Standard chat templates</span>
                </li>
              </ul>
              <a
                href="https://apps.apple.com/us/app/rizzgpt/id6754542069"
                target="_blank"
                rel="noopener noreferrer"
                className="mt-8 block w-full rounded-full bg-gray-200 px-6 py-3 font-semibold text-gray-900 hover:bg-gray-300 transition-colors text-center"
              >
                Download Free
              </a>
            </div>

            {/* Premium Tier */}
            <div className="rounded-3xl bg-gradient-to-br from-purple-600 to-pink-600 p-8 shadow-2xl ring-4 ring-purple-400">
              <div className="flex justify-between items-start">
                <h3 className="text-2xl font-bold text-white">Premium</h3>
                <span className="rounded-full bg-white px-3 py-1 text-sm font-semibold text-purple-600">
                  Popular
                </span>
              </div>
              <p className="mt-4 text-purple-100">Unlock your full potential</p>
              <p className="mt-6 flex items-baseline gap-1">
                <span className="text-5xl font-bold text-white">$9.99</span>
                <span className="text-purple-100">/month</span>
              </p>
              <ul className="mt-8 space-y-3">
                <li className="flex gap-3">
                  <span className="text-white">✓</span>
                  <span className="text-white">Unlimited conversation starters</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-white">✓</span>
                  <span className="text-white">Advanced AI profile analysis (GPT-4)</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-white">✓</span>
                  <span className="text-white">Real-time chat suggestions</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-white">✓</span>
                  <span className="text-white">Personalized dating strategy</span>
                </li>
                <li className="flex gap-3">
                  <span className="text-white">✓</span>
                  <span className="text-white">Priority support</span>
                </li>
              </ul>
              <a
                href="https://apps.apple.com/us/app/rizzgpt/id6754542069"
                target="_blank"
                rel="noopener noreferrer"
                className="mt-8 block w-full rounded-full bg-white px-6 py-3 font-semibold text-purple-600 hover:bg-purple-50 transition-all hover:scale-105 text-center"
              >
                Start Premium
              </a>
              <p className="mt-4 text-center text-sm text-purple-100">
                Save 33% with yearly billing ($79.99/year)
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section id="download" className="bg-white py-24">
        <div className="mx-auto max-w-7xl px-6 text-center">
          <h2 className="text-4xl font-bold text-gray-900">
            Ready to transform your dating life?
          </h2>
          <p className="mt-6 text-lg text-gray-600">
            Download RizzGPT today and start getting better matches and conversations
          </p>
          <div className="mt-10">
            <a
              href="https://apps.apple.com/us/app/rizzgpt/id6754542069"
              target="_blank"
              rel="noopener noreferrer"
              className="inline-block rounded-full bg-gradient-to-r from-purple-600 to-pink-600 px-12 py-4 text-lg font-semibold text-white shadow-lg hover:shadow-xl transition-all hover:scale-105"
            >
              Download on the App Store
            </a>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="bg-gray-900 py-12">
        <div className="mx-auto max-w-7xl px-6">
          <div className="flex flex-col items-center justify-between gap-6 sm:flex-row">
            <p className="text-gray-400">
              © 2025 RizzGPT. All rights reserved.
            </p>
            <div className="flex gap-6">
              <a href="/privacy" className="text-gray-400 hover:text-white transition-colors">
                Privacy Policy
              </a>
              <a href="/terms" className="text-gray-400 hover:text-white transition-colors">
                Terms of Service
              </a>
              <a href="mailto:support@rizzgpt.dev" className="text-gray-400 hover:text-white transition-colors">
                Support
              </a>
            </div>
          </div>
        </div>
      </footer>
    </div>
  );
}

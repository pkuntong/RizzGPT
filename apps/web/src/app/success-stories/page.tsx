'use client'

import { useState } from 'react'

// Testimonial types
interface Testimonial {
  id: string
  name: string
  avatar: string
  result: string
  quote: string
  improvement: number
  timeframe: string
  beforeMatches: number
  afterMatches: number
  beforeResponses: number
  afterResponses: number
  beforeDates: number
  afterDates: number
  featuredImage?: string
  videoUrl?: string
  submittedAt: Date
}

// Sample data (replace with real data from your database/Typeform)
const testimonials: Testimonial[] = [
  {
    id: '1',
    name: 'Alex M.',
    avatar: '👨‍💼',
    result: '3X MORE MATCHES',
    quote: 'Went from 2 matches/week to 6. The conversation starters actually work! I was skeptical at first, but after using RizzGPT for just two weeks, I saw real results.',
    improvement: 200,
    timeframe: '2 weeks',
    beforeMatches: 2,
    afterMatches: 6,
    beforeResponses: 1,
    afterResponses: 4,
    beforeDates: 0,
    afterDates: 2,
    submittedAt: new Date('2025-01-05')
  },
  {
    id: '2',
    name: 'Jordan K.',
    avatar: '👩‍🎨',
    result: 'FIRST DATE IN MONTHS',
    quote: 'Finally got a date after 3 months of nothing. The profile feedback was game-changing. I updated my photos based on the AI suggestions and rewrote my bio. The difference was immediate.',
    improvement: 999,
    timeframe: '3 weeks',
    beforeMatches: 1,
    afterMatches: 4,
    beforeResponses: 0,
    afterResponses: 3,
    beforeDates: 0,
    afterDates: 3,
    submittedAt: new Date('2025-01-08')
  },
  {
    id: '3',
    name: 'Sam P.',
    avatar: '👨‍🔬',
    result: '10X RESPONSE RATE',
    quote: 'My messages actually get responses now. The chat assistant is like having a wingman. I used to send boring openers and get ghosted. Now I have too many conversations to keep up with!',
    improvement: 900,
    timeframe: '1 month',
    beforeMatches: 3,
    afterMatches: 8,
    beforeResponses: 1,
    afterResponses: 7,
    beforeDates: 0,
    afterDates: 3,
    submittedAt: new Date('2025-01-12')
  },
  {
    id: '4',
    name: 'Casey T.',
    avatar: '👩‍💻',
    result: 'FOUND A RELATIONSHIP',
    quote: 'Used RizzGPT for 6 weeks and met someone amazing. Now we\'re 3 months strong! I honestly didn\'t expect to find something serious, but the app helped me present my authentic self better.',
    improvement: 500,
    timeframe: '6 weeks',
    beforeMatches: 2,
    afterMatches: 12,
    beforeResponses: 1,
    afterResponses: 8,
    beforeDates: 0,
    afterDates: 5,
    submittedAt: new Date('2024-12-20')
  },
  {
    id: '5',
    name: 'Morgan L.',
    avatar: '🧑‍🎨',
    result: '5X IMPROVEMENT',
    quote: 'Went from barely any matches to having multiple dates every week. The success tracker really motivated me to keep improving. Seeing the numbers go up week by week was addicting in the best way.',
    improvement: 400,
    timeframe: '4 weeks',
    beforeMatches: 2,
    afterMatches: 10,
    beforeResponses: 1,
    afterResponses: 7,
    beforeDates: 0,
    afterDates: 4,
    submittedAt: new Date('2025-01-10')
  },
  {
    id: '6',
    name: 'Riley H.',
    avatar: '👨‍🚀',
    result: '8X MORE DATES',
    quote: 'I was getting matches but could never convert to actual dates. RizzGPT taught me how to keep conversations engaging and suggest meetups naturally. Game changer.',
    improvement: 700,
    timeframe: '5 weeks',
    beforeMatches: 4,
    afterMatches: 9,
    beforeResponses: 2,
    afterResponses: 7,
    beforeDates: 1,
    afterDates: 8,
    submittedAt: new Date('2025-01-15')
  }
]

type FilterType = 'all' | 'high' | 'medium'
type SortType = 'recent' | 'improvement'

export default function SuccessStoriesPage() {
  const [filter, setFilter] = useState<FilterType>('all')
  const [sort, setSort] = useState<SortType>('recent')

  // Filter testimonials
  const filteredTestimonials = testimonials.filter(t => {
    if (filter === 'all') return true
    if (filter === 'high') return t.improvement >= 300
    if (filter === 'medium') return t.improvement >= 100 && t.improvement < 300
    return true
  })

  // Sort testimonials
  const sortedTestimonials = [...filteredTestimonials].sort((a, b) => {
    if (sort === 'recent') {
      return b.submittedAt.getTime() - a.submittedAt.getTime()
    } else {
      return b.improvement - a.improvement
    }
  })

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-pink-50 to-purple-50">
      {/* Header */}
      <header className="bg-white/80 backdrop-blur-sm border-b border-purple-100 sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <div className="flex items-center justify-between">
            <a href="/" className="flex items-center space-x-2">
              <span className="text-3xl">💬</span>
              <span className="text-2xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
                RizzGPT
              </span>
            </a>
            <a
              href="/"
              className="px-6 py-2 bg-gradient-to-r from-purple-600 to-pink-600 text-white rounded-lg font-semibold hover:shadow-lg transition-shadow"
            >
              Get Started
            </a>
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
        <div className="text-center">
          <h1 className="text-5xl sm:text-6xl font-bold mb-6">
            <span className="bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
              Real Results
            </span>
            <br />
            <span className="text-gray-900">from Real Users</span>
          </h1>
          <p className="text-xl text-gray-600 max-w-3xl mx-auto mb-8">
            See how RizzGPT helped over 1,200 people improve their dating success with measurable results
          </p>

          {/* Stats */}
          <div className="grid grid-cols-3 gap-8 max-w-3xl mx-auto mb-12">
            <div className="text-center">
              <div className="text-4xl font-bold bg-gradient-to-r from-green-600 to-emerald-600 bg-clip-text text-transparent mb-2">
                3.2X
              </div>
              <div className="text-sm text-gray-600">Average Improvement</div>
            </div>
            <div className="text-center">
              <div className="text-4xl font-bold bg-gradient-to-r from-blue-600 to-cyan-600 bg-clip-text text-transparent mb-2">
                87%
              </div>
              <div className="text-sm text-gray-600">Response Rate</div>
            </div>
            <div className="text-center">
              <div className="text-4xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent mb-2">
                4.8⭐
              </div>
              <div className="text-sm text-gray-600">App Rating</div>
            </div>
          </div>

          {/* Filters */}
          <div className="flex flex-wrap items-center justify-center gap-4 mb-8">
            <div className="flex gap-2">
              <button
                onClick={() => setFilter('all')}
                className={`px-4 py-2 rounded-lg font-medium transition-all ${
                  filter === 'all'
                    ? 'bg-purple-600 text-white shadow-lg'
                    : 'bg-white text-gray-700 hover:bg-purple-50'
                }`}
              >
                All Stories
              </button>
              <button
                onClick={() => setFilter('high')}
                className={`px-4 py-2 rounded-lg font-medium transition-all ${
                  filter === 'high'
                    ? 'bg-purple-600 text-white shadow-lg'
                    : 'bg-white text-gray-700 hover:bg-purple-50'
                }`}
              >
                3X+ Improvement
              </button>
              <button
                onClick={() => setFilter('medium')}
                className={`px-4 py-2 rounded-lg font-medium transition-all ${
                  filter === 'medium'
                    ? 'bg-purple-600 text-white shadow-lg'
                    : 'bg-white text-gray-700 hover:bg-purple-50'
                }`}
              >
                2X+ Improvement
              </button>
            </div>

            <div className="flex gap-2">
              <span className="text-gray-600 font-medium">Sort by:</span>
              <button
                onClick={() => setSort('recent')}
                className={`px-3 py-1 rounded font-medium ${
                  sort === 'recent' ? 'text-purple-600' : 'text-gray-500'
                }`}
              >
                Recent
              </button>
              <span className="text-gray-300">|</span>
              <button
                onClick={() => setSort('improvement')}
                className={`px-3 py-1 rounded font-medium ${
                  sort === 'improvement' ? 'text-purple-600' : 'text-gray-500'
                }`}
              >
                Improvement
              </button>
            </div>
          </div>
        </div>

        {/* Testimonials Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {sortedTestimonials.map((testimonial) => (
            <TestimonialCard key={testimonial.id} testimonial={testimonial} />
          ))}
        </div>

        {/* CTA Section */}
        <div className="mt-20 text-center bg-gradient-to-r from-purple-600 to-pink-600 rounded-2xl p-12 text-white">
          <h2 className="text-3xl font-bold mb-4">Ready to Write Your Success Story?</h2>
          <p className="text-xl mb-8 text-purple-100">
            Join 1,247 users who improved their dating results with RizzGPT
          </p>
          <a
            href="/"
            className="inline-block px-8 py-4 bg-white text-purple-600 rounded-lg font-bold text-lg hover:shadow-2xl transition-all transform hover:scale-105"
          >
            Start Your Free Trial
          </a>
        </div>
      </section>
    </div>
  )
}

// Testimonial Card Component
function TestimonialCard({ testimonial }: { testimonial: Testimonial }) {
  return (
    <div className="bg-white rounded-2xl shadow-lg hover:shadow-2xl transition-all duration-300 overflow-hidden group">
      {/* Header */}
      <div className="bg-gradient-to-br from-purple-50 to-pink-50 p-6">
        <div className="flex items-center space-x-4 mb-4">
          <div className="text-5xl">{testimonial.avatar}</div>
          <div>
            <h3 className="font-bold text-lg text-gray-900">{testimonial.name}</h3>
            <div className="inline-block px-3 py-1 bg-gradient-to-r from-green-500 to-emerald-500 text-white text-xs font-bold rounded-full">
              {testimonial.result}
            </div>
          </div>
        </div>

        {/* Improvement Badge */}
        <div className="text-center py-4">
          <div className="text-5xl font-black bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent">
            +{testimonial.improvement}%
          </div>
          <div className="text-sm text-gray-600 font-medium">Improvement</div>
        </div>
      </div>

      {/* Quote */}
      <div className="p-6">
        <p className="text-gray-700 italic leading-relaxed mb-6">
          &quot;{testimonial.quote}&quot;
        </p>

        {/* Stats Grid */}
        <div className="grid grid-cols-2 gap-4 mb-6">
          <StatChange
            label="Matches"
            before={testimonial.beforeMatches}
            after={testimonial.afterMatches}
            icon="💕"
          />
          <StatChange
            label="Responses"
            before={testimonial.beforeResponses}
            after={testimonial.afterResponses}
            icon="💬"
          />
          <StatChange
            label="Dates"
            before={testimonial.beforeDates}
            after={testimonial.afterDates}
            icon="📅"
          />
          <div className="col-span-2 text-center pt-2 border-t border-gray-100">
            <span className="text-sm text-gray-500">Timeframe: </span>
            <span className="text-sm font-semibold text-purple-600">{testimonial.timeframe}</span>
          </div>
        </div>
      </div>
    </div>
  )
}

// Stat Change Component
function StatChange({ label, before, after, icon }: { label: string; before: number; after: number; icon: string }) {
  const change = before > 0 ? Math.round(((after - before) / before) * 100) : 100

  return (
    <div className="text-center p-3 bg-gray-50 rounded-lg">
      <div className="text-2xl mb-1">{icon}</div>
      <div className="text-xs text-gray-500 mb-1">{label}</div>
      <div className="flex items-center justify-center space-x-2">
        <span className="text-sm text-gray-400">{before}</span>
        <span className="text-green-600 text-lg">→</span>
        <span className="text-lg font-bold text-purple-600">{after}</span>
      </div>
      <div className="text-xs text-green-600 font-semibold mt-1">
        +{change}%
      </div>
    </div>
  )
}

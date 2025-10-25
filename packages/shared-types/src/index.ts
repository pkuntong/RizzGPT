// User and Authentication Types
export interface User {
  id: string;
  email: string;
  name?: string;
  avatar_url?: string;
  created_at: string;
  updated_at: string;
}

export interface Profile {
  id: string;
  user_id: string;
  bio?: string;
  age?: number;
  location?: string;
  interests: string[];
  photos: string[];
  created_at: string;
  updated_at: string;
}

// Conversation and Chat Types
export interface Conversation {
  id: string;
  user_id: string;
  title: string;
  messages: Message[];
  created_at: string;
  updated_at: string;
}

export interface Message {
  id: string;
  conversation_id: string;
  role: 'user' | 'assistant';
  content: string;
  timestamp: string;
}

export interface ConversationStarter {
  id: string;
  user_id: string;
  match_name: string;
  match_interests: string[];
  opener: string;
  success_rate: number;
  is_favorite: boolean;
  created_at: string;
}

// Dating Strategy Types
export interface DatingStrategy {
  id: string;
  user_id: string;
  title: string;
  description: string;
  tips: string[];
  success_rate: number;
  created_at: string;
}

export interface SuccessMetric {
  id: string;
  user_id: string;
  metric_type: 'conversation_started' | 'date_scheduled' | 'relationship_formed';
  value: number;
  date: string;
}

// AI Response Types
export interface AIResponse {
  content: string;
  tone: 'flirty' | 'funny' | 'sincere' | 'thoughtful';
  context: 'first_message' | 'ongoing' | 'asking_out' | 'follow_up';
  success_probability: number;
}

// Error Types
export interface AppError {
  code: string;
  message: string;
  details?: any;
}

// API Response Types
export interface ApiResponse<T> {
  data?: T;
  error?: AppError;
  success: boolean;
}

// Form Types
export interface ProfileFormData {
  bio: string;
  age: number;
  location: string;
  interests: string[];
  photos: File[];
}

export interface ConversationFormData {
  match_name: string;
  match_interests: string[];
  context: string;
  tone: string;
}

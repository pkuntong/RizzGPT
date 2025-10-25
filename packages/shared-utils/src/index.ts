import { AIResponse, ConversationStarter, DatingStrategy } from '@rizzgpt/shared-types';

// Conversation Starter Generators
export const generateConversationStarters = (
  matchName: string,
  interests: string[],
  tone: 'flirty' | 'funny' | 'sincere' | 'thoughtful'
): ConversationStarter[] => {
  const starters: ConversationStarter[] = [];
  
  // Flirty starters
  if (tone === 'flirty') {
    starters.push({
      id: `flirty-${Date.now()}`,
      user_id: '',
      match_name: matchName,
      match_interests: interests,
      opener: `Hey ${matchName}, I couldn't help but notice your amazing taste in ${interests[0]}. Care to share your secret? 😉`,
      success_rate: 0.85,
      is_favorite: false,
      created_at: new Date().toISOString()
    });
  }
  
  // Funny starters
  if (tone === 'funny') {
    starters.push({
      id: `funny-${Date.now()}`,
      user_id: '',
      match_name: matchName,
      match_interests: interests,
      opener: `So ${matchName}, I hear you're into ${interests[0]}. I'm more of a professional at making bad jokes. Want to trade skills? 😄`,
      success_rate: 0.75,
      is_favorite: false,
      created_at: new Date().toISOString()
    });
  }
  
  return starters;
};

// Dating Strategy Generators
export const generateDatingStrategies = (userProfile: any): DatingStrategy[] => {
  return [
    {
      id: `strategy-${Date.now()}`,
      user_id: '',
      title: 'Authentic Connection',
      description: 'Focus on genuine conversations and shared interests',
      tips: [
        'Ask open-ended questions about their passions',
        'Share your own experiences and stories',
        'Find common ground in your interests'
      ],
      success_rate: 0.80,
      created_at: new Date().toISOString()
    }
  ];
};

// Success Rate Calculator
export const calculateSuccessRate = (
  responses: number,
  positiveOutcomes: number
): number => {
  if (responses === 0) return 0;
  return Math.round((positiveOutcomes / responses) * 100) / 100;
};

// Text Utilities
export const truncateText = (text: string, maxLength: number): string => {
  if (text.length <= maxLength) return text;
  return text.substring(0, maxLength) + '...';
};

export const capitalizeFirst = (text: string): string => {
  return text.charAt(0).toUpperCase() + text.slice(1).toLowerCase();
};

// Validation Utilities
export const validateEmail = (email: string): boolean => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

export const validateBio = (bio: string): { isValid: boolean; error?: string } => {
  if (bio.length < 10) {
    return { isValid: false, error: 'Bio must be at least 10 characters long' };
  }
  if (bio.length > 500) {
    return { isValid: false, error: 'Bio must be less than 500 characters' };
  }
  return { isValid: true };
};

// Date Utilities
export const formatDate = (date: string | Date): string => {
  const d = new Date(date);
  return d.toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

export const getRelativeTime = (date: string | Date): string => {
  const now = new Date();
  const then = new Date(date);
  const diffInSeconds = Math.floor((now.getTime() - then.getTime()) / 1000);
  
  if (diffInSeconds < 60) return 'just now';
  if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}m ago`;
  if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}h ago`;
  return `${Math.floor(diffInSeconds / 86400)}d ago`;
};

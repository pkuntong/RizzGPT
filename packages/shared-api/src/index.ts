import { createClient } from '@supabase/supabase-js';
import { User, Profile, Conversation, ConversationStarter, DatingStrategy, ApiResponse } from '@rizzgpt/shared-types';

// Supabase Configuration
const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || '';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || '';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

// API Client Class
export class RizzGPTApi {
  private supabase;

  constructor() {
    this.supabase = supabase;
  }

  // User Management
  async getCurrentUser(): Promise<ApiResponse<User | null>> {
    try {
      const { data: { user }, error } = await this.supabase.auth.getUser();
      
      if (error) {
        return { success: false, error: { code: 'AUTH_ERROR', message: error.message } };
      }
      
      return { success: true, data: user as User };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get current user' } 
      };
    }
  }

  async signIn(email: string, password: string): Promise<ApiResponse<User>> {
    try {
      const { data, error } = await this.supabase.auth.signInWithPassword({
        email,
        password
      });

      if (error) {
        return { success: false, error: { code: 'AUTH_ERROR', message: error.message } };
      }

      return { success: true, data: data.user as User };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to sign in' } 
      };
    }
  }

  async signUp(email: string, password: string): Promise<ApiResponse<User>> {
    try {
      const { data, error } = await this.supabase.auth.signUp({
        email,
        password
      });

      if (error) {
        return { success: false, error: { code: 'AUTH_ERROR', message: error.message } };
      }

      return { success: true, data: data.user as User };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to sign up' } 
      };
    }
  }

  // Profile Management
  async getProfile(userId: string): Promise<ApiResponse<Profile>> {
    try {
      const { data, error } = await this.supabase
        .from('profiles')
        .select('*')
        .eq('user_id', userId)
        .single();

      if (error) {
        return { success: false, error: { code: 'PROFILE_ERROR', message: error.message } };
      }

      return { success: true, data };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get profile' } 
      };
    }
  }

  async updateProfile(profile: Partial<Profile>): Promise<ApiResponse<Profile>> {
    try {
      const { data, error } = await this.supabase
        .from('profiles')
        .update(profile)
        .eq('user_id', profile.user_id)
        .select()
        .single();

      if (error) {
        return { success: false, error: { code: 'PROFILE_ERROR', message: error.message } };
      }

      return { success: true, data };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to update profile' } 
      };
    }
  }

  // Conversation Management
  async getConversations(userId: string): Promise<ApiResponse<Conversation[]>> {
    try {
      const { data, error } = await this.supabase
        .from('conversations')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', { ascending: false });

      if (error) {
        return { success: false, error: { code: 'CONVERSATION_ERROR', message: error.message } };
      }

      return { success: true, data: data || [] };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get conversations' } 
      };
    }
  }

  // Conversation Starters
  async getConversationStarters(userId: string): Promise<ApiResponse<ConversationStarter[]>> {
    try {
      const { data, error } = await this.supabase
        .from('conversation_starters')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', { ascending: false });

      if (error) {
        return { success: false, error: { code: 'STARTER_ERROR', message: error.message } };
      }

      return { success: true, data: data || [] };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get conversation starters' } 
      };
    }
  }

  async saveConversationStarter(starter: Omit<ConversationStarter, 'id' | 'created_at'>): Promise<ApiResponse<ConversationStarter>> {
    try {
      const { data, error } = await this.supabase
        .from('conversation_starters')
        .insert(starter)
        .select()
        .single();

      if (error) {
        return { success: false, error: { code: 'STARTER_ERROR', message: error.message } };
      }

      return { success: true, data };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to save conversation starter' } 
      };
    }
  }

  // Dating Strategies
  async getDatingStrategies(userId: string): Promise<ApiResponse<DatingStrategy[]>> {
    try {
      const { data, error } = await this.supabase
        .from('dating_strategies')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', { ascending: false });

      if (error) {
        return { success: false, error: { code: 'STRATEGY_ERROR', message: error.message } };
      }

      return { success: true, data: data || [] };
    } catch (error) {
      return { 
        success: false, 
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get dating strategies' } 
      };
    }
  }
}

// Export singleton instance
export const api = new RizzGPTApi();

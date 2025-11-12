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

  // Promo Code Management
  async validatePromoCode(
    code: string,
    userId: string,
    productType?: string
  ): Promise<ApiResponse<{
    valid: boolean;
    promo_code_id?: string;
    discount_type?: 'percentage' | 'fixed_amount' | 'free_period';
    discount_value?: number;
    description?: string;
    error?: string;
    message?: string;
  }>> {
    try {
      const { data, error } = await this.supabase.rpc('validate_promo_code', {
        promo_code_text: code.toUpperCase(),
        user_uuid: userId,
        product_type_param: productType || null
      });

      if (error) {
        return {
          success: false,
          error: { code: 'PROMO_CODE_ERROR', message: error.message }
        };
      }

      return { success: true, data };
    } catch (error) {
      return {
        success: false,
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to validate promo code' }
      };
    }
  }

  async applyPromoCodeDiscount(
    originalPrice: number,
    discountType: 'percentage' | 'fixed_amount' | 'free_period',
    discountValue: number
  ): Promise<ApiResponse<{
    discount_amount: number;
    final_price: number;
    original_price: number;
  }>> {
    try {
      const { data, error } = await this.supabase.rpc('apply_promo_code_discount', {
        original_price_param: originalPrice,
        discount_type_param: discountType,
        discount_value_param: discountValue
      });

      if (error) {
        return {
          success: false,
          error: { code: 'PROMO_CODE_ERROR', message: error.message }
        };
      }

      return { success: true, data };
    } catch (error) {
      return {
        success: false,
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to apply promo code discount' }
      };
    }
  }

  async redeemPromoCode(
    userId: string,
    promoCodeId: string,
    subscriptionEventId: string | null,
    discountAmount: number,
    originalPrice: number,
    finalPrice: number,
    productType: string
  ): Promise<ApiResponse<{ redemption_id: string }>> {
    try {
      const { data, error } = await this.supabase.rpc('redeem_promo_code', {
        user_uuid: userId,
        promo_code_id_param: promoCodeId,
        subscription_event_id_param: subscriptionEventId,
        discount_amount_param: discountAmount,
        original_price_param: originalPrice,
        final_price_param: finalPrice,
        product_type_param: productType
      });

      if (error) {
        return {
          success: false,
          error: { code: 'PROMO_CODE_ERROR', message: error.message }
        };
      }

      return { success: true, data: { redemption_id: data } };
    } catch (error) {
      return {
        success: false,
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to redeem promo code' }
      };
    }
  }

  async getUserPromoRedemptions(userId: string): Promise<ApiResponse<any[]>> {
    try {
      const { data, error } = await this.supabase
        .from('promo_code_redemptions')
        .select(`
          *,
          promo_codes (
            code,
            description,
            discount_type,
            discount_value
          )
        `)
        .eq('user_id', userId)
        .order('redeemed_at', { ascending: false });

      if (error) {
        return {
          success: false,
          error: { code: 'PROMO_CODE_ERROR', message: error.message }
        };
      }

      return { success: true, data: data || [] };
    } catch (error) {
      return {
        success: false,
        error: { code: 'UNKNOWN_ERROR', message: 'Failed to get promo redemptions' }
      };
    }
  }
}

// Export singleton instance
export const api = new RizzGPTApi();

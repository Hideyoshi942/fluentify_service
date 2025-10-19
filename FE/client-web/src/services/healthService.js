import { identityServiceClient, courseServiceClient } from '../configurations/httpClient'
import { API_CONFIG } from '../configurations/configuration'

// Health Checker Service
export const getHealthStatus = async () => {
  try {
    console.log('🏥 Fetching health status...')
    const response = await courseServiceClient.get(API_CONFIG.HEALTH_CHECKER)
    console.log('✅ Health status fetched successfully:', response.data)
    return response.data
  } catch (error) {
    console.error('❌ Error fetching health status:', error)
    throw error
  }
}

// User Management Service
export const getCountAccounts = async () => {
  try {
    console.log('👥 Fetching account count...')
    
    const response = await identityServiceClient.get(API_CONFIG.GET_COUNT_ACCOUNT)
    console.log('✅ Account count fetched successfully:', response.data)
    return response.data
  } catch (error) {
    console.error('❌ Error fetching account count:', error)
    throw error
  }
}

// Active Sessions Service
export const getActiveSessions = async () => {
  try {
    console.log('🔐 Fetching active sessions...')
    
    const response = await identityServiceClient.get(API_CONFIG.USER_LOGIN_API)
    console.log('✅ Active sessions fetched successfully:', response.data)
    return response.data
  } catch (error) {
    console.error('❌ Error fetching active sessions:', error)
    throw error
  }
}

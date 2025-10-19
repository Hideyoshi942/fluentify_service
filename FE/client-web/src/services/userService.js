import { API_CONFIG } from "../configurations/configuration";
import httpClient from "../configurations/httpClient";
import { getToken } from "../stores/localStorage";

export const isValidPassword = async () => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.IS_VALID_PASSWORD, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    } catch (error) {
        console.error("Error validating password:", error)
        throw error
    }
}

export const createPasswordUserGoogle = async (password) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.CREATE_PASSWORD_USER_GOOGLE, password, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }   
        })
        return response.data
    } catch (error) {
        console.error("Error creating password user google:", error)
        throw error
    }
}

export const setUserPassword = async (setPasswordRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.SET_PASSWORD, setPasswordRequest, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    } catch (error) {
        console.error("Error setting user password:", error)
        throw error
    }
}

export const getMyProfile = async () => {
    try {
        const response = await httpClient.identityServiceClient.get(API_CONFIG.GET_MY_PROFILE,
            {
                headers: {
                    'Authorization': `Bearer ${getToken()}`
                }
            }
        )
        return response.data
    } catch (error) {
        console.error("Error getting user profile:", error)
        throw error
    }
}

export const updateMyProfile = async (profileUpdateRequest) => {
    try {
        const response = await httpClient.identityServiceClient.put(
            API_CONFIG.UPDATE_MY_PROFILE,
            profileUpdateRequest,
            {
                headers: {
                    'Authorization': `Bearer ${getToken()}`
                }
            }
        )
        return response.data
    } catch (error) {
        console.error("Error updating user profile:", error)
        throw error
    }
}

// Private API for updating only the avatar image
export const updateMyProfileAvatar = async (file) => {
    try {
        const formData = new FormData();
        formData.append('avatar', file);

        const response = await httpClient.identityServiceClient.put(
            API_CONFIG.UPDATE_MY_PROFILE_AVATAR,
            formData,
            {
                headers: {
                    'Authorization': `Bearer ${getToken()}`,
                    'Content-Type': 'multipart/form-data'
                }
            }
        )
        return response.data
    } catch (error) {
        console.error("Error updating avatar:", error)
        throw error
    }
}

export const getAllUsers = async (request = null) => {
    try {
        let url = API_CONFIG.GET_ALL_ACCOUNT
        
        // Add query parameters if request is provided
        if (request && request.toQueryParams) {
            const queryParams = request.toQueryParams()
            if (queryParams) {
                url += `?${queryParams}`
            }
        }
        
        const response = await httpClient.identityServiceClient.get(url, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    }
    catch (error) {
        console.error("Error getting all users:", error)
        throw error
    }
}   

export const deleteUser = async (userId) => {
    try {
        const url = `${API_CONFIG.USERS_API}/${encodeURIComponent(userId)}`
        const response = await httpClient.identityServiceClient.delete(url, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    }
    catch (error) {
        console.error("Error deleting user:", error)
        throw error
    }
}

export const getListAllAccounts = async () => {
    try {
        const url = API_CONFIG.GET_LIST_ALL_ACCOUNT
        const response = await httpClient.identityServiceClient.get(url, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    } catch (error) {
        console.error("Error getting list all accounts:", error)
        throw error
    }
}

export const getProfileByAccountId = async (userId) => {
    try {
        const url = `${API_CONFIG.GET_PROFILE_BY_ACCOUNT_ID}/${encodeURIComponent(userId)}`
        const response = await httpClient.identityServiceClient.get(url, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    } catch (error) {
        console.error("Error getting profile by account id:", error)
        throw error
    }
}

export const updateUserProfileAvatar = async (email, file) => {
    try {
        const formData = new FormData();
        formData.append('email', email);
        formData.append('avatar', file);

        const response = await httpClient.identityServiceClient.put(
            API_CONFIG.UPDATE_USER_AVATAR_PROFILE + '/' + email,
            formData,
            {
                headers: {
                    'Authorization': `Bearer ${getToken()}`,
                    'Content-Type': 'multipart/form-data'
                }
            }
        )
        return response.data
    } catch (error) {
        console.error("Error updating avatar:", error)
        throw error
    }
}

export const getMyEnrolledCourses = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.My_ENROLL_COURSE, {
            headers: {
                'Authorization': `Bearer ${getToken()}`
            }
        })
        return response.data
    } catch (error) {
        console.error("Error getting my enrolled courses:", error)
        throw error
    }
}

export const introspectToken = async () => {
    try {
        const token = getToken()
        if (!token) {
            throw new Error('No token found')
        }
        
        const requestBody = {
            token: token
        }
        
        const response = await httpClient.identityServiceClient.post(API_CONFIG.IS_VALID_TOKEN, requestBody, {
            headers: {
                'Content-Type': 'application/json'
            }
        })
        return response.data
    } catch (error) {
        console.error("Error introspecting token:", error)
        throw error
    }
}
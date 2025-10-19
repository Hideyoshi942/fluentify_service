import { removeToken, setToken, setRole } from "../stores/localStorage";
import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";
import { IntrospectRequest } from "../dto/requests/auth/introspectRequest";
import { RefreshRequest } from "../dto/requests/auth/refreshRequest";
import { handleLogout } from "../utils/authUtils";

export const register = async (userCreationRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.REGISTER, userCreationRequest);
        return response;
    } catch (error) {
        console.error("Error registering user:", error);
        throw error;
    }
}

export const logIn = async (loginRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.LOGIN, loginRequest);
        setToken(response.data?.result?.token);
        setRole(response.data?.result?.role);
        return response;
    } catch (error) {
        console.error("Error logging in:", error);
        throw error;
    }
}

export const logOut = async (logoutRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.LOGOUT, logoutRequest);
        handleLogout();
        return response;
    } catch (error) {
        console.error("Error logging out:", error);
        // Even if logout fails, clear local data and redirect
        handleLogout();
        throw error;
    }
}

export const forgotPassword = async (forgotPasswordRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.FORGOT_PASSWORD, forgotPasswordRequest);
        return response;
    } catch (error) {
        console.error("Error forgot password:", error);
        throw error;
    }
}

export const verifyForgotPasswordCode = async (verifyForgotPasswordCodeRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.VERIFY_FORGOT_PASSWORD_CODE, verifyForgotPasswordCodeRequest);
        return response;
    } catch (error) {
        console.error("Error verifying forgot password code:", error);
        throw error;
    }
}

export const resetPassword = async (resetPasswordRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(API_CONFIG.RESET_PASSWORD, resetPasswordRequest);
        return response;
    } catch (error) {
        console.error("Error resetting password:", error);
        throw error;
    }
}

export const introspect = async (token) => {
    try {
        const response = await httpClient.identityServiceClient.post(
            API_CONFIG.IS_VALID_TOKEN,
            new IntrospectRequest(token)
        );
        return response.data;
    } catch (error) {
        console.error("Error introspecting token:", error);
        throw error;
    }
}

export const refreshToken = async (token) => {
    try {
        const response = await httpClient.identityServiceClient.post(
            API_CONFIG.REFRESH_TOKEN,
            new RefreshRequest(token)
        );
        const newToken = response.data?.result?.token || response.data?.result?.accessToken;
        if (newToken) {
            setToken(newToken);
        }
        return response.data;
    } catch (error) {
        console.error("Error refreshing token:", error);
        throw error;
    }
}

export const changePassword = async (changePasswordRequest) => {
    try {
        const response = await httpClient.identityServiceClient.post(
            API_CONFIG.CHANGE_PASSWORD,
            changePasswordRequest
        );
        return response.data;
    } catch (error) {
        console.error("Error changing password:", error);
        throw error;
    }
}
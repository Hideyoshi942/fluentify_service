export const KEY_ACCESS_TOKEN = 'access_token'
export const KEY_ROLE = 'role'

export const setToken = (token) => {
    localStorage.setItem(KEY_ACCESS_TOKEN, token)
}

export const getToken = () => {
    return localStorage.getItem(KEY_ACCESS_TOKEN)
}

export const removeToken = () => {
    localStorage.removeItem(KEY_ACCESS_TOKEN)
}

export const setRole = (role) => {
    localStorage.setItem(KEY_ROLE, role)
}

export const getRole = () => {
    return localStorage.getItem(KEY_ROLE)
}

export const removeRole = () => {
    localStorage.removeItem(KEY_ROLE)
}
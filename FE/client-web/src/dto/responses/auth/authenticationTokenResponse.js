export class AuthenticationTokenResponse {
    constructor(token, expiryTime, role) {
        this.token = token;
        this.expiryTime = expiryTime;
        this.role = role;
    }
}
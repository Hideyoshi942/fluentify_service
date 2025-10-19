export class ResetPasswordRequest {
    constructor(email, newPassword) {
        this.email = email;
        this.newPassword = newPassword;
    }
}
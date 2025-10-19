export class ChangePasswordRequest {
    constructor(currentPassword, newPassword) {
        this.currentPassword = currentPassword;
        this.newPassword = newPassword;
    }
}

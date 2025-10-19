export class VerifyForgotPasswordCodeRequest {
    constructor(email, code) {
        this.email = email;
        this.code = code;
    }
}
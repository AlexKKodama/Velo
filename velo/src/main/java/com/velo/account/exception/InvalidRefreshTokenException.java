package com.velo.account.exception;

public class InvalidRefreshTokenException extends RuntimeException{
    public InvalidRefreshTokenException(){
        super("Invalid or expired refresh token");
    }
}

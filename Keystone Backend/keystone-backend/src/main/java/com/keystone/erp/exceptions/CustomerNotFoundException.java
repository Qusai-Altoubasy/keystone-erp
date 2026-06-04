package com.keystone.erp.exceptions;

public class CustomerNotFoundException extends RuntimeException{
    public CustomerNotFoundException(String id){
        super("الزبون غير موجود : " + id);
    }
}

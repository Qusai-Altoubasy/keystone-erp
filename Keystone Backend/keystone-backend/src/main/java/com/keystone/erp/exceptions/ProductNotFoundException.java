package com.keystone.erp.exceptions;

public class ProductNotFoundException extends RuntimeException {
    public ProductNotFoundException(String id) {
        super("المنتج غير موجود : " + id);
    }
}
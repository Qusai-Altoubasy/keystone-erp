package com.keystone.erp.exceptions;

public class NegativeInvoiceException extends RuntimeException {
    public NegativeInvoiceException(String text) {
        super(text);
    }
}

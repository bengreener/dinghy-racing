package com.bginfosys.dinghyracing.exceptions;

public class EntryDoesNotAllowOperationException extends DomainRuleException {

	private static final long serialVersionUID = 1L;
	
	public EntryDoesNotAllowOperationException(String message) {
		super(message);
	}
	
	public EntryDoesNotAllowOperationException(String message, Throwable cause) {
		super(message, cause);
	}
	
}

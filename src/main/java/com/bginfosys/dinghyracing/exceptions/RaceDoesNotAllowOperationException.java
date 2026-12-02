package com.bginfosys.dinghyracing.exceptions;

public class RaceDoesNotAllowOperationException extends DomainRuleException {

	private static final long serialVersionUID = 1L;
	
	public RaceDoesNotAllowOperationException(String message) {
		super(message);
	}
	
	public RaceDoesNotAllowOperationException(String message, Throwable cause) {
		super(message, cause);
	}
	
}

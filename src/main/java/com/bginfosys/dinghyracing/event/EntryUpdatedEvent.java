package com.bginfosys.dinghyracing.event;

import com.bginfosys.dinghyracing.model.Entry;

public class EntryUpdatedEvent {
	
	private Entry entry;
	
	public EntryUpdatedEvent(Entry entry) {
		this.entry = entry;
	}
	
	public Entry getEntry() {
		return entry;
	}
}

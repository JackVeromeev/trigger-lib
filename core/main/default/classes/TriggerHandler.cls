/**
 * @description Main Trigger Handler class.
 * You can use the class as base class and extend with single TriggerHandler or implement the event based interfaces separately.
 * Override `on[Before|After][Insert|Update|Delete|Undelete]` methods to inject the logic calls
 * In trigger use trigger for all events and call the `.run()` method
 * @author Yakau Verameyeu
 */
public abstract without sharing class TriggerHandler implements
		TriggerHandler.BeforeInsert,
		TriggerHandler.AfterInsert,
		TriggerHandler.BeforeUpdate,
		TriggerHandler.AfterUpdate,
		TriggerHandler.BeforeDelete,
		TriggerHandler.AfterDelete,
		TriggerHandler.AfterUndelete,
		TriggerHandler.DisableOption,
		TriggerHandler.WithIdentifier
{

	/// Disable transaction scoped data

	/**
	 * Flag showing if the Triggers are disabled
	 */
	private static Boolean isDisableAllTriggers = false;

	/**
	 * Set of the SObjects triggers for which are disabled
	 */
	private static Set<Schema.SObjectType> disabledObjects = new Set<Schema.SObjectType>();

	/**
	 * Set of identifiers which are disabled (not running). To use it, the handler must implement TriggerHandler.WithIdentifier and provide a hashable key to store
	 */
	private static Set<Object> disabledIdentifiers = new Set<Object>();

	/// static Run method

	/**
	 * Runs a handler for the supplied context when it is enabled, then dispatches the matching event method.
	 * @param handler Handler that implements an event interface or extends TriggerHandler.
	 * @param context Trigger context used to determine the event and its records.
	 */
	public static void run(Object handler, TriggerHandler.Context context) {
		if (TriggerHandler.isTriggerEnabled(handler, context)) {
			TriggerHandler.selectTriggerMethod(handler, context);
		}
	}

	// Static enable/disable manipulation on All Triggers. Quickest way to disable triggers

	/**
	 * Returns whether all triggers are currently disabled in this transaction.
	 * @return True if all triggers are disabled.
	 */
	public static Boolean isDisabledAllTriggers() {
		return TriggerHandler.isDisableAllTriggers;
	}

	/**
	 * Enables all triggers.
	 * @return Whether all triggers were disabled before this call.
	 */
	public static Boolean enableAll() {
		Boolean previousValue = TriggerHandler.isDisableAllTriggers;
		TriggerHandler.isDisableAllTriggers = false;
		return previousValue;
	}

	/**
	 * Disables all triggers.
	 * @return Whether all triggers were already disabled.
	 */
	public static Boolean disableAll() {
		Boolean previousValue = TriggerHandler.isDisableAllTriggers;
		TriggerHandler.isDisableAllTriggers = true;
		return previousValue;
	}

	/**
	 * Sets whether all triggers are disabled.
	 * @param isDisabled True to disable all triggers; false to enable them.
	 * @return Whether all triggers were disabled before this call.
	 */
	public static Boolean setDisableAll(Boolean isDisabled) {
		Boolean previousValue = TriggerHandler.isDisableAllTriggers;
		TriggerHandler.isDisableAllTriggers = isDisabled;
		return previousValue;
	}

	// Static enable/disable by SObject Type

	/**
	 * Returns whether triggers for the specified object type are disabled.
	 * @param selectedObjectType Object type to check.
	 * @return True if triggers for this object type are disabled.
	 */
	public static Boolean isDisabledByObject(Schema.SObjectType selectedObjectType) {
		return TriggerHandler.disabledObjects.contains(selectedObjectType);
	}

	/**
	 * Enables triggers for the specified object type.
	 * @param selectedObjectType Object type to enable.
	 * @return Whether triggers for this object type were disabled before this call.
	 */
	public static Boolean enableByObject(Schema.SObjectType selectedObjectType) {
		Boolean previousValue = TriggerHandler.disabledObjects.contains(selectedObjectType);
		TriggerHandler.disabledObjects.remove(selectedObjectType);
		return previousValue;
	}

	/**
	 * Enables triggers for every object type.
	 * @return True if any object types were disabled before this call.
	 */
	public static Boolean enableAllByObject() {
		Boolean wasFilled = !TriggerHandler.disabledObjects.isEmpty();
		TriggerHandler.disabledObjects.clear();
		return wasFilled;
	}

	/**
	 * Disables triggers for the specified object type.
	 * @param selectedObjectType Object type to disable.
	 * @return Whether triggers for this object type were already disabled.
	 */
	public static Boolean disableByObject(Schema.SObjectType selectedObjectType) {
		Boolean previousValue = TriggerHandler.disabledObjects.contains(selectedObjectType);
		TriggerHandler.disabledObjects.add(selectedObjectType);
		return previousValue;
	}

	/**
	 * Sets whether triggers for the specified object type are disabled.
	 * @param selectedObjectType Object type to update.
	 * @param isDisabled True to disable triggers for the object; false to enable them.
	 * @return Whether triggers for this object type were disabled before this call.
	 */
	public static Boolean setDisableByObject(Schema.SObjectType selectedObjectType, Boolean isDisabled) {
		Boolean previousValue = TriggerHandler.disabledObjects.contains(selectedObjectType);
		if (isDisabled) {
			TriggerHandler.disabledObjects.add(selectedObjectType);
		} else {
			TriggerHandler.disabledObjects.remove(selectedObjectType);
		}
		return previousValue;
	}

	// Static enable/disable by Identifier. It could be either String, or Type or whatsoever

	/**
	 * Returns whether the specified identifier is disabled.
	 * @param identifier Identifier to check.
	 * @return True if the identifier is disabled.
	 */
	public static Boolean isDisabledByIdentifier(Object identifier) {
		return TriggerHandler.disabledIdentifiers.contains(identifier);
	}

	/**
	 * Enables handlers associated with the specified identifier.
	 * @param identifier Identifier to enable.
	 * @return Whether the identifier was disabled before this call.
	 */
	public static Boolean enableByIdentifier(Object identifier) {
		Boolean previousValue = TriggerHandler.disabledIdentifiers.contains(identifier);
		TriggerHandler.disabledIdentifiers.remove(identifier);
		return previousValue;
	}

	/**
	 * Enables all identifiers.
	 * @return True if any identifiers were disabled before this call.
	 */
	public static Boolean enableAllByIdentifier() {
		Boolean wasFilled = !TriggerHandler.disabledIdentifiers.isEmpty();
		TriggerHandler.disabledIdentifiers.clear();
		return wasFilled;
	}

	/**
	 * Disables handlers associated with the specified identifier.
	 * @param identifier Identifier to disable.
	 * @return Whether the identifier was already disabled.
	 */
	public static Boolean disableByIdentifier(Object identifier) {
		Boolean previousValue = TriggerHandler.disabledIdentifiers.contains(identifier);
		TriggerHandler.disabledIdentifiers.add(identifier);
		return previousValue;
	}

	/**
	 * Sets whether the specified identifier is disabled.
	 * @param identifier Identifier to update.
	 * @param isDisabled True to disable the identifier; false to enable it.
	 * @return Whether the identifier was disabled before this call.
	 */
	public static Boolean setDisableByIdentifier(Object identifier, Boolean isDisabled) {
		Boolean previousValue = TriggerHandler.disabledIdentifiers.contains(identifier);
		if (isDisabled) {
			TriggerHandler.disabledIdentifiers.add(identifier);
		} else {
			TriggerHandler.disabledIdentifiers.remove(identifier);
		}
		return previousValue;
	}

	// public static helper methods

	/**
	 * Builds a context from the collections exposed by the current Apex trigger.
	 * @return Context describing the current trigger operation and records.
	 */
	public static TriggerHandler.Context composeTriggerContext() {
		return new TriggerHandler.Context(
			Trigger.operationType,
			Trigger.new,
			Trigger.newMap,
			Trigger.old,
			Trigger.oldMap
		);
	}

	/**
	 * Checks whether a handler should run based on global, handler, object, and identifier disable settings.
	 * @param handler Handler to check.
	 * @param context Context whose record object type is checked against object-level settings.
	 * @return True when the handler is enabled for the supplied context.
	 */
	public static Boolean isTriggerEnabled(Object handler, TriggerHandler.Context context) {
		return (
			!TriggerHandler.isDisableAllTriggers &&
			(
				!(handler instanceOf TriggerHandler.DisableOption) ||
				!((TriggerHandler.DisableOption) handler).isDisabled()
			) &&
			(
				TriggerHandler.disabledObjects.isEmpty() ||
				!TriggerHandler.disabledObjects.contains(context.getRecordObjectType())
			) &&
			(
				TriggerHandler.disabledIdentifiers.isEmpty() ||
				!(
					(
						handler instanceOf TriggerHandler.WithIdentifier &&
						TriggerHandler.disabledIdentifiers.contains(((TriggerHandler.WithIdentifier) handler).getIdentifier())
					) ||
					(
						handler instanceOf TriggerHandler.WithIdentifiers &&
						TriggerHandler.anyIdentifierDisabled(((TriggerHandler.WithIdentifiers) handler).getIdentifiers())
					)
				)
			)
		);
	}

	private static void selectTriggerMethod(Object handler, TriggerHandler.Context context) {
		switch on context.operation {
			when BEFORE_INSERT {
				if (handler instanceOf TriggerHandler.BeforeInsert) {
					((TriggerHandler.BeforeInsert) handler).onBeforeInsert(context.newList);
				}
			}
			when AFTER_INSERT {
				if (handler instanceOf TriggerHandler.AfterInsert) {
					((TriggerHandler.AfterInsert) handler).onAfterInsert(context.newList, context.newMap);
				}
			}
			when BEFORE_UPDATE {
				if (handler instanceOf TriggerHandler.BeforeUpdate) {
					((TriggerHandler.BeforeUpdate) handler).onBeforeUpdate(context.newList, context.newMap, context.oldList, context.oldMap);
				}
			}
			when AFTER_UPDATE {
				if (handler instanceOf TriggerHandler.AfterUpdate) {
					((TriggerHandler.AfterUpdate) handler).onAfterUpdate(context.newList, context.newMap, context.oldList, context.oldMap);
				}
			}
			when BEFORE_DELETE {
				if (handler instanceOf TriggerHandler.BeforeDelete) {
					((TriggerHandler.BeforeDelete) handler).onBeforeDelete(context.oldList, context.oldMap);
				}
			}
			when AFTER_DELETE {
				if (handler instanceOf TriggerHandler.AfterDelete) {
					((TriggerHandler.AfterDelete) handler).onAfterDelete(context.oldList, context.oldMap);
				}
			}
			when AFTER_UNDELETE {
				if (handler instanceOf TriggerHandler.AfterUndelete) {
					((TriggerHandler.AfterUndelete) handler).onAfterUndelete(context.newList, context.newMap);
				}
			}
		}
	}

	/**
	 * Runs this handler using the context composed from the current Apex trigger.
	 */
	public virtual void run() {
		TriggerHandler.run(this, TriggerHandler.composeTriggerContext());
	}

	/**
	 * Runs this handler using an explicitly supplied context.
	 * @param context Context that determines the event and records.
	 */
	public virtual void run(TriggerHandler.Context context) {
		TriggerHandler.run(this, context);
	}

	/// Overridable logic methods

	/**
	 * Handles a before-insert operation. Override to add handler logic.
	 * @param newList Records being inserted.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock')
	public virtual void onBeforeInsert(List<SObject> newList) {}

	/**
	 * Handles an after-insert operation. Override to add handler logic.
	 * @param newList Inserted records.
	 * @param newMap Inserted records keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock')
	public virtual void onAfterInsert(List<SObject> newList, Map<Id, SObject> newMap) {}

	/**
	 * Handles a before-update operation. Override to add handler logic.
	 * @param newList Records with their pending updates.
	 * @param newMap Updated records keyed by Id.
	 * @param oldList Records before the update.
	 * @param oldMap Previous records keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock,PMD.ExcessiveParameterList')
	public virtual void onBeforeUpdate(List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap) {}

	/**
	 * Handles an after-update operation. Override to add handler logic.
	 * @param newList Updated records.
	 * @param newMap Updated records keyed by Id.
	 * @param oldList Records before the update.
	 * @param oldMap Previous records keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock,PMD.ExcessiveParameterList')
	public virtual void onAfterUpdate(List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap) {}

	/**
	 * Handles a before-delete operation. Override to add handler logic.
	 * @param oldList Records being deleted.
	 * @param oldMap Records being deleted, keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock')
	public virtual void onBeforeDelete(List<SObject> oldList, Map<Id, SObject> oldMap) {}

	/**
	 * Handles an after-delete operation. Override to add handler logic.
	 * @param oldList Deleted records.
	 * @param oldMap Deleted records keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock')
	public virtual void onAfterDelete(List<SObject> oldList, Map<Id, SObject> oldMap) {}

	/**
	 * Handles an after-undelete operation. Override to add handler logic.
	 * @param newList Restored records.
	 * @param newMap Restored records keyed by Id.
	 */
	@SuppressWarnings('PMD.EmptyStatementBlock')
	public virtual void onAfterUndelete(List<SObject> newList, Map<Id, SObject> newMap) {}

	/**
	 * Indicates whether this handler should be skipped. Override to provide handler-specific disable logic.
	 * @return True to skip this handler; otherwise false.
	 */
	public virtual Boolean isDisabled() {
		return false;
	}

	/**
	 * Returns the identifier used to disable this handler.
	 * @return Identifier for this handler, or null when it has no identifier.
	 */
	public virtual Object getIdentifier() {
		return null;
	}

	// interfaces and internal classes

	public interface BeforeInsert {
		/**
		 * Handles a before-insert operation.
		 * @param newList Records being inserted.
		 */
		void onBeforeInsert(List<SObject> newList);
	}

	public interface AfterInsert {
		/**
		 * Handles an after-insert operation.
		 * @param newList Inserted records.
		 * @param newMap Inserted records keyed by Id.
		 */
		void onAfterInsert(List<SObject> newList, Map<Id, SObject> newMap);
	}

	@SuppressWarnings('PMD.ExcessiveParameterList')
	public interface BeforeUpdate {
		/**
		 * Handles a before-update operation.
		 * @param newList Records with their pending updates.
		 * @param newMap Updated records keyed by Id.
		 * @param oldList Records before the update.
		 * @param oldMap Previous records keyed by Id.
		 */
		void onBeforeUpdate(List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap);
	}

	@SuppressWarnings('PMD.ExcessiveParameterList')
	public interface AfterUpdate {
		/**
		 * Handles an after-update operation.
		 * @param newList Updated records.
		 * @param newMap Updated records keyed by Id.
		 * @param oldList Records before the update.
		 * @param oldMap Previous records keyed by Id.
		 */
		void onAfterUpdate(List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap);
	}

	public interface BeforeDelete {
		/**
		 * Handles a before-delete operation.
		 * @param oldList Records being deleted.
		 * @param oldMap Records being deleted, keyed by Id.
		 */
		void onBeforeDelete(List<SObject> oldList, Map<Id, SObject> oldMap);
	}

	public interface AfterDelete {
		/**
		 * Handles an after-delete operation.
		 * @param oldList Deleted records.
		 * @param oldMap Deleted records keyed by Id.
		 */
		void onAfterDelete(List<SObject> oldList, Map<Id, SObject> oldMap);
	}

	public interface AfterUndelete {
		/**
		 * Handles an after-undelete operation.
		 * @param newList Restored records.
		 * @param newMap Restored records keyed by Id.
		 */
		void onAfterUndelete(List<SObject> newList, Map<Id, SObject> newMap);
	}

	public interface DisableOption {
		/**
		 * Indicates whether the implementing handler should be skipped.
		 * @return True to skip the handler; otherwise false.
		 */
		Boolean isDisabled();
	}

	public interface WithIdentifier {
		/**
		 * Returns the identifier used to disable the implementing handler.
		 * @return Identifier for the handler, or null when it has no identifier.
		 */
		Object getIdentifier();
	}

	public interface WithIdentifiers {
		/**
		 * Returns identifiers used to disable the implementing handler.
		 * @return Handler identifiers.
		 */
		Set<Object> getIdentifiers();
	}

	public class Context {
		public System.TriggerOperation operation;

		public List<SObject> newList { get; set; }
		public Map<Id, SObject> newMap { get; set; }

		public List<SObject> oldList { get; set; }
		public Map<Id, SObject> oldMap { get; set; }

		private Schema.SObjectType type;

		/**
		 * Creates a context from the operation and all trigger record collections.
		 * @param operation Trigger operation represented by this context.
		 * @param newList New records, when available for the operation.
		 * @param newMap New records keyed by Id, when available for the operation.
		 * @param oldList Previous records, when available for the operation.
		 * @param oldMap Previous records keyed by Id, when available for the operation.
		 */
		public Context(
			System.TriggerOperation operation,
			List<SObject> newList,
			Map<Id, SObject> newMap,
			List<SObject> oldList,
			Map<Id, SObject> oldMap
		) {
			this.operation = operation;
			this.newList = newList;
			this.newMap = newMap;
			this.oldList = oldList;
			this.oldMap = oldMap;
		}

		// The trigger-list overload mirrors which collections Salesforce exposes for each operation.
		/**
		 * Creates a context from the record collection exposed for the specified trigger operation.
		 * New and old lists and maps are assigned according to the operation.
		 * @param operation Trigger operation represented by this context.
		 * @param triggerList Records exposed by the trigger for this operation.
		 */
		public Context(
			System.TriggerOperation operation,
			List<SObject> triggerList
		) {
			this(
				operation,
				(
					operation == TriggerOperation.BEFORE_DELETE ||
					operation == TriggerOperation.AFTER_DELETE
				) ? null : triggerList,
				(
					operation == TriggerOperation.BEFORE_DELETE ||
					operation == TriggerOperation.AFTER_DELETE ||
					operation == TriggerOperation.BEFORE_INSERT
				) ? null : new Map<Id, SObject>(triggerList),
				(
					operation == TriggerOperation.BEFORE_INSERT ||
					operation == TriggerOperation.AFTER_INSERT ||
					operation == TriggerOperation.AFTER_UNDELETE
				) ? null : triggerList,
				(
					operation == TriggerOperation.BEFORE_INSERT ||
					operation == TriggerOperation.AFTER_INSERT ||
					operation == TriggerOperation.AFTER_UNDELETE
				) ? null : new Map<Id, SObject>(triggerList)
			);
		}

		/**
		 * Creates a context from new and old record lists and builds their maps by Id.
		 * @param operation Trigger operation represented by this context.
		 * @param newList New records.
		 * @param oldList Previous records.
		 */
		public Context(
			System.TriggerOperation operation,
			List<SObject> newList,
			List<SObject> oldList
		) {
			this(
				operation,
				newList,
				new Map<Id, SObject>(newList),
				oldList,
				new Map<Id, SObject>(oldList)
			);
		}

		/**
		 * Creates a context from new records and an old-record map.
		 * @param operation Trigger operation represented by this context.
		 * @param newList New records.
		 * @param oldMap Previous records keyed by Id.
		 */
		public Context(
			System.TriggerOperation operation,
			List<SObject> newList,
			Map<Id, SObject> oldMap
		) {
			this(
				operation,
				newList,
				new Map<Id, SObject>(newList),
				oldMap.values(),
				oldMap
			);
		}

		/**
		 * Creates a context containing one new and one old record.
		 * @param operation Trigger operation represented by this context.
		 * @param newRecord New record.
		 * @param oldRecord Previous record.
		 */
		public Context(
			System.TriggerOperation operation,
			SObject newRecord,
			SObject oldRecord
		) {
			this(
				operation,
				new List<SObject>{newRecord},
				new Map<Id, SObject>{newRecord.Id => newRecord},
				new List<SObject>{oldRecord},
				new Map<Id, SObject>{newRecord.Id => oldRecord}
			);
		}

		/**
		 * Returns the SObject type represented by the context's records.
		 * New records are checked first, followed by old records.
		 * @return Record SObject type, or null if neither list contains a record.
		 */
		public Schema.SObjectType getRecordObjectType() {
			if (this.type == null) {
				if (this.newList != null && !this.newList.isEmpty()) {
					this.type = this.newList[0].getSObjectType();
				}
				// Delete contexts have no new records, so resolve their type from the old records.
				if (this.type == null && this.oldList != null && !this.oldList.isEmpty()) {
					this.type = this.oldList[0].getSObjectType();
				}
			}
			return this.type;
		}
	}

	/// private static methods

	private static Boolean anyIdentifierDisabled(Set<Object> identifiers) {
		if (identifiers == null || identifiers.isEmpty()) {
			return false;
		}
		for (Object identifier : identifiers) {
			if (TriggerHandler.disabledIdentifiers.contains(identifier)) {
				return true;
			}
		}
		return false;
	}
}
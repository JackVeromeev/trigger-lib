@IsTest
class TriggerHandlerTest {

	public class EmptyImplementation extends TriggerHandler {}

	public class PartialImplementation implements TriggerHandler.BeforeInsert {
		public Integer invokedCount = 0;
		public void onBeforeInsert(List<SObject> newList) {
			this.invokedCount++;
		}
	}

	// method invocation on event

	@IsTest
	static void run_whenBeforeInsertAndEnabled_invokesBeforeInsert() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);

		handler.run(context);

		Assert.areEqual(1, handler.beforeInsertCallTimes, 'onBeforeInsert should be called');
		Assert.areEqual(1, handler.capturedNewList.size(), 'Should capture new list');
	}

	@IsTest
	static void run_whenAfterInsertAndEnabled_invokesAfterInsert() {
		Account acc = new Account(
			Id = '001000000000000AAA',
			Name = 'Test Account'
		);
		List<SObject> newList = new List<SObject>{ acc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.AFTER_INSERT, newList);

		handler.run(context);

		Assert.areEqual(1, handler.afterInsertCallTimes, 'onAfterInsert should be called');
		Assert.areEqual(1, handler.capturedNewList.size(), 'Should capture new list');
		Assert.areEqual(1, handler.capturedNewMap.size(), 'Should capture new map');
	}

	@IsTest
	static void run_whenBeforeUpdateAndEnabled_invokesBeforeUpdate() {
		Account oldAcc = new Account(
			Id = '001000000000000AAA',
			Name = 'Old Account'
		);
		Account newAcc = new Account(
			Id = '001000000000000AAA',
			Name = 'New Account'
		);

		List<SObject> newList = new List<SObject>{ newAcc };
		Map<Id, SObject> newMap = new Map<Id, SObject>{ newAcc.Id => newAcc };
		List<SObject> oldList = new List<SObject>{ oldAcc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ oldAcc.Id => oldAcc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_UPDATE, newList, newMap, oldList, oldMap);

		handler.run(context);

		Assert.areEqual(1, handler.beforeUpdateCallTimes, 'onBeforeUpdate should be called');
		Assert.areEqual(1, handler.capturedNewList.size(), 'Should capture new list');
		Assert.areEqual(1, handler.capturedOldList.size(), 'Should capture old list');
	}

	@IsTest
	static void run_whenAfterUpdateAndEnabled_invokesAfterUpdate() {
		Account oldAcc = new Account(Name = 'Old Account');
		oldAcc.Id = '001000000000000AAA';
		Account newAcc = new Account(Name = 'New Account');
		newAcc.Id = '001000000000000AAA';

		List<SObject> newList = new List<SObject>{ newAcc };
		Map<Id, SObject> newMap = new Map<Id, SObject>{ newAcc.Id => newAcc };
		List<SObject> oldList = new List<SObject>{ oldAcc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ oldAcc.Id => oldAcc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.AFTER_UPDATE, newList, newMap, oldList, oldMap);

		handler.run(context);

		Assert.areEqual(1, handler.afterUpdateCallTimes, 'onAfterUpdate should be called');
		Assert.areEqual(1, handler.capturedNewList.size(), 'Should capture new list');
		Assert.areEqual(1, handler.capturedOldList.size(), 'Should capture old list');
	}

	@IsTest
	static void run_whenBeforeDeleteAndEnabled_invokesBeforeDelete() {
		Account acc = new Account(Name = 'Test Account');
		acc.Id = '001000000000000AAA';
		List<SObject> oldList = new List<SObject>{ acc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ acc.Id => acc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_DELETE, oldList);

		handler.run(context);

		Assert.areEqual(1, handler.beforeDeleteCallTimes, 'onBeforeDelete should be called');
		Assert.areEqual(1, handler.capturedOldList.size(), 'Should capture old list');
	}

	@IsTest
	static void run_whenAfterDeleteAndEnabled_invokesAfterDelete() {
		Account acc = new Account(Name = 'Test Account');
		acc.Id = '001000000000000AAA';
		List<SObject> oldList = new List<SObject>{ acc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ acc.Id => acc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.AFTER_DELETE, oldList);

		handler.run(context);

		Assert.areEqual(1, handler.afterDeleteCallTimes, 'onAfterDelete should be called');
		Assert.areEqual(1, handler.capturedOldList.size(), 'Should capture old list');
	}

	@IsTest
	static void run_whenAfterUndeleteAndEnabled_invokesAfterUndelete() {
		Account acc = new Account(Name = 'Test Account');
		acc.Id = '001000000000000AAA';
		List<SObject> newList = new List<SObject>{ acc };
		Map<Id, SObject> newMap = new Map<Id, SObject>{ acc.Id => acc };

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.AFTER_UNDELETE, newList, newMap, null, null);

		handler.run(context);

		Assert.areEqual(1, handler.afterUndeleteCallTimes, 'onAfterUndelete should be called');
		Assert.areEqual(1, handler.capturedNewList.size(), 'Should capture new list');
	}

	@IsTest
	static void run_whenBaseSubclassHasNoOverrides_remainsEnabledAndNoErrorOnInvocation() {
		EmptyImplementation handler = new EmptyImplementation();
		Id accountId = '001000000000000AAA';
		TriggerHandler.Context context = new TriggerHandler.Context(
			TriggerOperation.BEFORE_INSERT,
			new List<SObject>{ new Account(Id = accountId, Name = 'Test Account') },
			new Map<Id, SObject>{accountId => new Account(Id = accountId, Name = 'Test Account') },
			new List<SObject>{ new Account(Id = accountId, Name = 'Test Account') },
			new Map<Id, SObject>{accountId => new Account(Id = accountId, Name = 'Test Account') }
		);

		Assert.isNull(handler.getIdentifier(), 'default get identifier must return null');

		Assert.isTrue(TriggerHandler.isTriggerEnabled(handler, context), 'An empty base subclass should be enabled by default');
		handler.run(context);

		context.operation = TriggerOperation.AFTER_INSERT;
		handler.run(context);

		context.operation = TriggerOperation.BEFORE_UPDATE;
		handler.run(context);

		context.operation = TriggerOperation.AFTER_UPDATE;
		handler.run(context);

		context.operation = TriggerOperation.BEFORE_DELETE;
		handler.run(context);

		context.operation = TriggerOperation.AFTER_DELETE;
		handler.run(context);

		context.operation = TriggerOperation.AFTER_UNDELETE;
		handler.run(context);
	}

	@IsTest
	static void composeTriggerContext_ReturnsNullInNotTrigger() {
		TriggerHandler.Context ctx = TriggerHandler.composeTriggerContext();
		Assert.isNull(ctx.operation, 'operation in no trigger is null');
		Assert.isNull(ctx.newList, 'newList in no trigger is null');
		Assert.isNull(ctx.newMap, 'newMap in no trigger is null');
		Assert.isNull(ctx.oldList, 'oldList in no trigger is null');
		Assert.isNull(ctx.oldMap, 'oldMap in no trigger is null');
	}

	@IsTest
	static void run_whenHandlerImplementsOnlyBeforeInsert_dispatchesOnlyBeforeInsert() {
		PartialImplementation handler = new PartialImplementation();
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };

		TriggerHandler.run(
			handler,
			new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList)
		);
		Assert.areEqual(1, handler.invokedCount, 'The implemented event should be dispatched');

		acc.Id = '001000000000000AAA';
		TriggerHandler.run(
			handler,
			new TriggerHandler.Context(TriggerOperation.AFTER_INSERT, newList)
		);
		Assert.areEqual(1, handler.invokedCount, 'An unimplemented event should be ignored');
	}

	// invoke on disable

	@IsTest
	static void run_whenAllTriggersDisabled_skipsHandler() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };

		Boolean previousValue = TriggerHandler.disableAll();
		Assert.isFalse(previousValue, 'TriggerHandler.disableAll must return false when disable All was not set before');
		Assert.isTrue(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return true when disable All was set via TriggerHandler.disableAll');
		previousValue = TriggerHandler.disableAll();
		Assert.isTrue(previousValue, 'TriggerHandler.disableAll must return true when disable All was set before');
		Assert.isTrue(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return true when disable All was set twice via TriggerHandler.disableAll');


		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);

		handler.run(context);
		Assert.areEqual(0, handler.beforeInsertCallTimes, 'Handler should not be called when all triggers are disabled');

		previousValue = TriggerHandler.enableAll();
		Assert.isTrue(previousValue, 'TriggerHandler.enableAll must return true when disable All was set before');
		Assert.isFalse(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return false when disable All was unset via TriggerHandler.enableAll');
		previousValue = TriggerHandler.enableAll();
		Assert.isFalse(previousValue, 'TriggerHandler.enableAll must return false when disable All was unset before');
		Assert.isFalse(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return false when disable All was unset twice via TriggerHandler.enableAll');

		handler.run(context);
		Assert.areEqual(1, handler.beforeInsertCallTimes, 'Handler should be called when all triggers are enabled');
	}

	@IsTest
	static void run_whenGlobalDisableToggled_skipsThenInvokesHandler() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };

		// Test with true (disabled)
		Boolean previousDisableAll = TriggerHandler.setDisableAll(true);
		Assert.isFalse(previousDisableAll, 'TriggerHandler.setDisableAll must return false when disable All was not set before');
		Assert.isTrue(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return true when disable All was set');
		previousDisableAll = TriggerHandler.setDisableAll(true);
		Assert.isTrue(previousDisableAll, 'TriggerHandler.setDisableAll must return true when disable All was already set');
		Assert.isTrue(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must remain true');

		TriggerHandlerImplTest handler1 = new TriggerHandlerImplTest();
		TriggerHandler.Context context1 = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);
		handler1.run(context1);

		Assert.areEqual(0, handler1.beforeInsertCallTimes, 'Handler should not be called when disabled');

		// Test with false (enabled)
		previousDisableAll = TriggerHandler.setDisableAll(false);
		Assert.isTrue(previousDisableAll, 'TriggerHandler.setDisableAll must return true when disable All was set before');
		Assert.isFalse(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must return false when disable All was unset');
		previousDisableAll = TriggerHandler.setDisableAll(false);
		Assert.isFalse(previousDisableAll, 'TriggerHandler.setDisableAll must return false when disable All was already unset');
		Assert.isFalse(TriggerHandler.isDisabledAllTriggers(), 'TriggerHandler.isDisabledAllTriggers() must remain false');

		TriggerHandlerImplTest handler2 = new TriggerHandlerImplTest();
		TriggerHandler.Context context2 = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);
		handler2.run(context2);

		Assert.areEqual(1, handler2.beforeInsertCallTimes, 'Handler should be called when enabled');
	}

	@IsTest
	static void run_whenObjectDisabledThenEnabled_skipsThenInvokesHandler() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };
		Schema.SObjectType accountType = Account.SObjectType;

		Boolean wasDisabled = TriggerHandler.disableByObject(accountType);
		Assert.isFalse(wasDisabled, 'disableByObject should return false when the object was enabled');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should be disabled');
		wasDisabled = TriggerHandler.disableByObject(accountType);
		Assert.isTrue(wasDisabled, 'disableByObject should return true when the object was already disabled');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should remain disabled');

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);
		handler.run(context);
		Assert.areEqual(0, handler.beforeInsertCallTimes, 'Handler should not be called when object type is disabled');

		wasDisabled = TriggerHandler.enableByObject(accountType);
		Assert.isTrue(wasDisabled, 'enableByObject should return true when the object was disabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should be enabled');
		wasDisabled = TriggerHandler.enableByObject(accountType);
		Assert.isFalse(wasDisabled, 'enableByObject should return false when the object was already enabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should remain enabled');

		handler.run(context);
		Assert.areEqual(1, handler.beforeInsertCallTimes, 'Handler should run after the object is enabled');
	}

	@IsTest
	static void run_whenObjectDisableSettingToggled_returnsPreviousState() {
		Schema.SObjectType accountType = Account.SObjectType;

		Boolean wasDisabled = TriggerHandler.setDisableByObject(accountType, true);
		Assert.isFalse(wasDisabled, 'setDisableByObject should return the previous enabled state');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should be disabled');
		wasDisabled = TriggerHandler.setDisableByObject(accountType, true);
		Assert.isTrue(wasDisabled, 'setDisableByObject should return true when it was already disabled');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should remain disabled');

		wasDisabled = TriggerHandler.setDisableByObject(accountType, false);
		Assert.isTrue(wasDisabled, 'setDisableByObject should return true when it was disabled before');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should be enabled');
		wasDisabled = TriggerHandler.setDisableByObject(accountType, false);
		Assert.isFalse(wasDisabled, 'setDisableByObject should return false when it was already enabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should remain enabled');
	}

	@IsTest
	static void run_whenAllObjectsEnabled_clearsDisabledObjectsOnce() {
		Schema.SObjectType accountType = Account.SObjectType;
		Schema.SObjectType contactType = Contact.SObjectType;

		TriggerHandler.disableByObject(accountType);
		TriggerHandler.disableByObject(contactType);
		Boolean wasDisabled = TriggerHandler.enableAllByObject();
		Assert.isTrue(wasDisabled, 'enableAllByObject should return true when objects were disabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Account should be enabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(contactType), 'Contact should be enabled');
		wasDisabled = TriggerHandler.enableAllByObject();
		Assert.isFalse(wasDisabled, 'enableAllByObject should return false when all objects were already enabled');
	}

	@IsTest
	static void run_whenObjectDisabledForDelete_skipsBeforeAndAfterDelete() {
		Account acc = new Account(
			Id = '001000000000000AAA',
			Name = 'Deleted'
		);
		List<SObject> oldList = new List<SObject>{ acc };
		Schema.SObjectType accountType = Account.SObjectType;

		Boolean wasDisabled = TriggerHandler.disableByObject(accountType);
		Assert.isFalse(wasDisabled, 'disableByObject should return false when the object was enabled');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should be disabled');
		wasDisabled = TriggerHandler.disableByObject(accountType);
		Assert.isTrue(wasDisabled, 'disableByObject should return true when the object was already disabled');
		Assert.isTrue(TriggerHandler.isDisabledByObject(accountType), 'Object should remain disabled');

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		handler.run(new TriggerHandler.Context(TriggerOperation.BEFORE_DELETE, oldList));
		handler.run(new TriggerHandler.Context(TriggerOperation.AFTER_DELETE, oldList));
		Assert.areEqual(0, handler.beforeDeleteCallTimes, 'Before-delete handler should be skipped for a disabled object');
		Assert.areEqual(0, handler.afterDeleteCallTimes, 'After-delete handler should be skipped for a disabled object');

		wasDisabled = TriggerHandler.enableByObject(accountType);
		Assert.isTrue(wasDisabled, 'enableByObject should return true when the object was disabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should be enabled');
		wasDisabled = TriggerHandler.enableByObject(accountType);
		Assert.isFalse(wasDisabled, 'enableByObject should return false when the object was already enabled');
		Assert.isFalse(TriggerHandler.isDisabledByObject(accountType), 'Object should remain enabled');

		handler.run(new TriggerHandler.Context(TriggerOperation.BEFORE_DELETE, oldList));
		handler.run(new TriggerHandler.Context(TriggerOperation.AFTER_DELETE, oldList));
		Assert.areEqual(1, handler.beforeDeleteCallTimes, 'Before-delete handler should run after the object is enabled');
		Assert.areEqual(1, handler.afterDeleteCallTimes, 'After-delete handler should run after the object is enabled');
	}

	@IsTest
	static void run_whenIdentifierDisabledThenEnabled_skipsThenInvokesHandler() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };
		String identifier = 'testIdentifier';

		Boolean wasDisabled = TriggerHandler.disableByIdentifier(identifier);
		Assert.isFalse(wasDisabled, 'disableByIdentifier should return false when the identifier was enabled');
		Assert.isTrue(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should be disabled');
		wasDisabled = TriggerHandler.disableByIdentifier(identifier);
		Assert.isTrue(wasDisabled, 'disableByIdentifier should return true when the identifier was already disabled');
		Assert.isTrue(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should remain disabled');

		TriggerHandlerImplTest handler = new TriggerHandlerImplTest(identifier);
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);
		handler.run(context);
		Assert.areEqual(0, handler.beforeInsertCallTimes, 'Handler should not be called when identifier is disabled');

		wasDisabled = TriggerHandler.enableByIdentifier(identifier);
		Assert.isTrue(wasDisabled, 'enableByIdentifier should return true when the identifier was disabled');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should be enabled');
		wasDisabled = TriggerHandler.enableByIdentifier(identifier);
		Assert.isFalse(wasDisabled, 'enableByIdentifier should return false when the identifier was already enabled');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should remain enabled');

		handler.run(context);
		Assert.areEqual(1, handler.beforeInsertCallTimes, 'Handler should run after the identifier is enabled');
	}

	@IsTest
	static void run_whenIdentifierDisableSettingToggled_returnsPreviousState() {
		String identifier = 'testIdentifier';

		Boolean wasDisabled = TriggerHandler.setDisableByIdentifier(identifier, true);
		Assert.isFalse(wasDisabled, 'setDisableByIdentifier should return the previous enabled state');
		Assert.isTrue(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should be disabled');
		wasDisabled = TriggerHandler.setDisableByIdentifier(identifier, true);
		Assert.isTrue(wasDisabled, 'setDisableByIdentifier should return true when it was already disabled');
		Assert.isTrue(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should remain disabled');

		wasDisabled = TriggerHandler.setDisableByIdentifier(identifier, false);
		Assert.isTrue(wasDisabled, 'setDisableByIdentifier should return true when it was disabled before');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should be enabled');
		wasDisabled = TriggerHandler.setDisableByIdentifier(identifier, false);
		Assert.isFalse(wasDisabled, 'setDisableByIdentifier should return false when it was already enabled');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(identifier), 'Identifier should remain enabled');
	}

	@IsTest
	static void run_whenAllIdentifiersEnabled_clearsDisabledIdentifiersOnce() {
		String firstIdentifier = 'first';
		String secondIdentifier = 'second';

		TriggerHandler.disableByIdentifier(firstIdentifier);
		TriggerHandler.disableByIdentifier(secondIdentifier);
		Boolean wasDisabled = TriggerHandler.enableAllByIdentifier();
		Assert.isTrue(wasDisabled, 'enableAllByIdentifier should return true when identifiers were disabled');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(firstIdentifier), 'First identifier should be enabled');
		Assert.isFalse(TriggerHandler.isDisabledByIdentifier(secondIdentifier), 'Second identifier should be enabled');
		wasDisabled = TriggerHandler.enableAllByIdentifier();
		Assert.isFalse(wasDisabled, 'enableAllByIdentifier should return false when all identifiers were already enabled');
	}

	@IsTest
	static void run_whenHandlerDisabled_skipsHandler() {
		// Create a custom handler that returns true for isDisabled
		TriggerHandlerImplTest disabledHandler = new TriggerHandlerImplTest();
		disabledHandler.isCustomDisabled = true;

		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };
		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);

		disabledHandler.run(context);

		Assert.areEqual(0, disabledHandler.beforeInsertCallTimes, 'Handler should not be called when isDisabled returns true');
	}

	@IsTest
	static void run_whenIdentifierDisabled_skipsOnlyMatchingHandler() {
		Account acc = new Account(Name = 'Test Account');
		List<SObject> newList = new List<SObject>{ acc };

		String identifier1 = 'handler1';
		String identifier2 = 'handler2';

		// Disable only handler1
		TriggerHandler.disableByIdentifier(identifier1);

		TriggerHandlerImplTest handler1 = new TriggerHandlerImplTest(identifier1);
		TriggerHandlerImplTest handler2 = new TriggerHandlerImplTest(identifier2);

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);

		handler1.run(context);
		handler2.run(context);

		Assert.areEqual(0, handler1.beforeInsertCallTimes, 'Handler1 should be disabled');
		Assert.areEqual(1, handler2.beforeInsertCallTimes, 'Handler2 should be enabled');

		// Cleanup
		TriggerHandler.enableByIdentifier(identifier1);
	}

	@IsTest
	static void run_whenAnyHandlerIdentifierIsDisabled_skipsHandler() {
		String unmatchedIdentifier = 'not-in-handler-set';
		String matchingIdentifier = 'second';
		TriggerHandlerImplTest handler = new TriggerHandlerImplTest();
		handler.identifiers.addAll(new Set<Object>{ 'first', matchingIdentifier, 'third' });
		TriggerHandler.Context context = new TriggerHandler.Context(
			TriggerOperation.BEFORE_INSERT,
			new List<SObject>{ new Account(Name = 'Test Account') }
		);

		TriggerHandler.disableByIdentifier(unmatchedIdentifier);
		handler.run(context);
		Assert.areEqual(1, handler.beforeInsertCallTimes, 'A disabled identifier outside the handler set should not block it');

		TriggerHandler.disableByIdentifier(matchingIdentifier);
		handler.run(context);
		Assert.areEqual(1, handler.beforeInsertCallTimes, 'One matching disabled identifier should block the handler');

		TriggerHandler.enableByIdentifier(matchingIdentifier);
		handler.run(context);
		Assert.areEqual(2, handler.beforeInsertCallTimes, 'The handler should run after its matching identifier is enabled');

		TriggerHandler.enableByIdentifier(unmatchedIdentifier);
	}

	@IsTest
	static void contextConstructor_whenGivenMaps_preservesAllCollections() {
		Account oldAcc = new Account(Name = 'Old');
		oldAcc.Id = '001000000000000AAA';
		Account newAcc = new Account(Name = 'New');
		newAcc.Id = '001000000000000AAA';

		List<SObject> newList = new List<SObject>{ newAcc };
		Map<Id, SObject> newMap = new Map<Id, SObject>{ newAcc.Id => newAcc };
		List<SObject> oldList = new List<SObject>{ oldAcc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ oldAcc.Id => oldAcc };

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_UPDATE, newList, newMap, oldList, oldMap);

		Assert.areEqual(TriggerOperation.BEFORE_UPDATE, context.operation, 'Operation should be set correctly');
		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.areEqual(1, context.oldList.size(), 'Old list should be set');
		Assert.areEqual(1, context.newMap.size(), 'New map should be set');
		Assert.areEqual(1, context.oldMap.size(), 'Old map should be set');
	}

	@IsTest
	static void contextConstructor_whenGivenSingleRecords_buildsCollections() {
		Account oldAcc = new Account(Name = 'Old');
		oldAcc.Id = '001000000000000AAA';
		Account newAcc = new Account(Name = 'New');
		newAcc.Id = '001000000000000AAA';

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_UPDATE, newAcc, oldAcc);

		Assert.areEqual(TriggerOperation.BEFORE_UPDATE, context.operation, 'Operation should be set correctly');
		Assert.areEqual(1, context.newList.size(), 'New list should contain single record');
		Assert.areEqual(1, context.oldList.size(), 'Old list should contain single record');
	}

	@IsTest
	static void contextConstructor_whenGivenNewAndOldLists_buildsMaps() {
		Account oldAcc = new Account(Name = 'Old');
		oldAcc.Id = '001000000000000AAA';
		Account newAcc = new Account(Name = 'New');
		newAcc.Id = '001000000000000AAA';

		List<SObject> newList = new List<SObject>{ newAcc };
		List<SObject> oldList = new List<SObject>{ oldAcc };

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_UPDATE, newList, oldList);

		Assert.areEqual(TriggerOperation.BEFORE_UPDATE, context.operation, 'Operation should be set correctly');
		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.areEqual(1, context.oldList.size(), 'Old list should be set');
		Assert.areEqual(1, context.newMap.size(), 'New map should be auto-created');
		Assert.areEqual(1, context.oldMap.size(), 'Old map should be auto-created');
	}

	@IsTest
	static void contextConstructor_whenGivenNewListAndOldMap_buildsOldList() {
		Account oldAcc = new Account(Name = 'Old');
		oldAcc.Id = '001000000000000AAA';
		Account newAcc = new Account(Name = 'New');
		newAcc.Id = '001000000000000AAA';

		List<SObject> newList = new List<SObject>{ newAcc };
		Map<Id, SObject> oldMap = new Map<Id, SObject>{ oldAcc.Id => oldAcc };

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_UPDATE, newList, oldMap);

		Assert.areEqual(TriggerOperation.BEFORE_UPDATE, context.operation, 'Operation should be set correctly');
		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.areEqual(1, context.oldList.size(), 'Old list should be created from old map values');
		Assert.areEqual(1, context.oldMap.size(), 'Old map should be set');
	}

	@IsTest
	static void contextConstructor_whenBeforeInsert_preservesAvailableCollections() {
		Account acc = new Account(Name = 'Test');
		List<SObject> newList = new List<SObject>{ acc };

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, newList);

		Assert.areEqual(TriggerOperation.BEFORE_INSERT, context.operation, 'Operation should be BEFORE_INSERT');
		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.isNull(context.oldList, 'Old list should be null for BEFORE_INSERT');
		Assert.isNull(context.newMap, 'New map should be null for BEFORE_INSERT');
		Assert.isNull(context.oldMap, 'Old map should be null for BEFORE_INSERT');
	}

	@IsTest
	static void contextConstructor_whenBeforeDelete_preservesAvailableCollections() {
		Account acc = new Account(Name = 'Test');
		acc.Id = '001000000000000AAA';
		List<SObject> oldList = new List<SObject>{ acc };

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_DELETE, oldList);

		Assert.areEqual(TriggerOperation.BEFORE_DELETE, context.operation, 'Operation should be BEFORE_DELETE');
		Assert.areEqual(1, context.oldList.size(), 'Old list should be set');
		Assert.isNull(context.newList, 'New list should be null for BEFORE_DELETE');
		Assert.isNull(context.newMap, 'New map should be null for BEFORE_DELETE');
		Assert.areEqual(Account.SObjectType, context.getRecordObjectType(), 'Object type should be resolved from old records');
	}

	@IsTest
	static void contextConstructor_whenNewListEmpty_returnsNullObjectType() {
		List<SObject> emptyNewList = new List<SObject>();

		TriggerHandler.Context context = new TriggerHandler.Context(TriggerOperation.BEFORE_INSERT, emptyNewList);

		Assert.areEqual(TriggerOperation.BEFORE_INSERT, context.operation, 'Operation should be set');
		Assert.areEqual(0, context.newList.size(), 'New list should be empty');
		Assert.isNull(context.getRecordObjectType(), 'Object type should be null when both record lists are empty');
	}

	@IsTest
	static void contextConstructor_whenAfterInsert_buildsNewMapOnly() {
		Account acc = new Account(
			Id = '001000000000000AAA',
			Name = 'Inserted'
		);

		TriggerHandler.Context context = new TriggerHandler.Context(
			TriggerOperation.AFTER_INSERT,
			new List<SObject>{ acc }
		);

		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.areEqual(1, context.newMap.size(), 'New map should be created');
		Assert.isNull(context.oldList, 'Old list should be null for AFTER_INSERT');
		Assert.isNull(context.oldMap, 'Old map should be null for AFTER_INSERT');
		Assert.areEqual(Account.SObjectType, context.getRecordObjectType(), 'Object type should be resolved from new records');
	}

	@IsTest
	static void contextConstructor_whenAfterUndelete_buildsNewMapOnly() {
		Account acc = new Account(
			Id = '001000000000000AAA',
			Name = 'Restored'
		);

		TriggerHandler.Context context = new TriggerHandler.Context(
			TriggerOperation.AFTER_UNDELETE,
			new List<SObject>{ acc }
		);

		Assert.areEqual(1, context.newList.size(), 'New list should be set');
		Assert.areEqual(1, context.newMap.size(), 'New map should be created');
		Assert.isNull(context.oldList, 'Old list should be null for AFTER_UNDELETE');
		Assert.isNull(context.oldMap, 'Old map should be null for AFTER_UNDELETE');
		Assert.areEqual(Account.SObjectType, context.getRecordObjectType(), 'Object type should be resolved from new records');
	}
}
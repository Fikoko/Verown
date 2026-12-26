# The public functions of cJSON, as cJSON.h and its README describe them. See docs/cjson.md.
# Two things are not said here:
# - Functions like cJSON_AddItemToObject only take the item if they succeed. Here, they always do.
#   So a leak after a failed call is not reported. Few programs test for this. To find these leaks, write `into o if result` instead of `into o`.
# - cJSON_CreateObjectReference and cJSON_CreateArrayReference, whose result must not outlive the argument, are left out.
#   So is the text given to cJSON_CreateStringReference and cJSON_AddItemToObjectCS: it is not tracked, and must stay.
# Functions like cJSON_DeleteItemFromObject release a part of an object, or take it out: `prune`. Pointers that were found in the object before, or in
# something around it, may not be used any more. This is also so if they point to another part.
trust cJSON_Parse(borrow) -> owned
trust cJSON_ParseWithLength(borrow, untracked) -> owned
trust cJSON_ParseWithOpts(borrow, untracked, untracked) -> owned
trust cJSON_ParseWithLengthOpts(borrow, untracked, untracked, untracked) -> owned
trust cJSON_Print(borrow) -> owned
trust cJSON_PrintUnformatted(borrow) -> owned
trust cJSON_PrintBuffered(borrow, untracked, untracked) -> owned
trust cJSON_PrintPreallocated(borrow, borrow, untracked, untracked)
trust cJSON_Delete(drop)
trust cJSON_GetArraySize(borrow)
trust cJSON_GetArrayItem(borrow o, untracked) -> borrow o
trust cJSON_GetObjectItem(borrow o, borrow) -> borrow o
trust cJSON_GetObjectItemCaseSensitive(borrow o, borrow) -> borrow o
trust cJSON_HasObjectItem(borrow, borrow)
trust cJSON_GetErrorPtr()
trust cJSON_GetStringValue(borrow o) -> borrow o
trust cJSON_GetNumberValue(borrow)
trust cJSON_Version()
trust cJSON_CreateNull() -> owned
trust cJSON_CreateTrue() -> owned
trust cJSON_CreateFalse() -> owned
trust cJSON_CreateBool(untracked) -> owned
trust cJSON_CreateNumber(untracked) -> owned
trust cJSON_CreateString(borrow) -> owned
trust cJSON_CreateRaw(borrow) -> owned
trust cJSON_CreateArray() -> owned
trust cJSON_CreateObject() -> owned
trust cJSON_CreateIntArray(borrow, untracked) -> owned
trust cJSON_CreateFloatArray(borrow, untracked) -> owned
trust cJSON_CreateDoubleArray(borrow, untracked) -> owned
trust cJSON_CreateStringArray(borrow, untracked) -> owned
trust cJSON_AddItemToArray(borrow o, into o)
trust cJSON_AddItemToObject(borrow o, borrow, into o)
trust cJSON_AddItemToObjectCS(borrow o, untracked, into o)
trust cJSON_DetachItemFromArray(prune, untracked) -> owned
trust cJSON_DetachItemFromObject(prune, borrow) -> owned
trust cJSON_DetachItemFromObjectCaseSensitive(prune, borrow) -> owned
trust cJSON_DetachItemViaPointer(prune, borrow) -> owned
trust cJSON_InsertItemInArray(borrow o, untracked, into o)
trust cJSON_ReplaceItemInArray(prune o, untracked, into o)
trust cJSON_ReplaceItemInObject(prune o, borrow, into o)
trust cJSON_ReplaceItemInObjectCaseSensitive(prune o, borrow, into o)
trust cJSON_ReplaceItemViaPointer(prune o, borrow, into o)
trust cJSON_Duplicate(borrow, untracked) -> owned
trust cJSON_Compare(borrow, borrow, untracked)
trust cJSON_Minify(borrow)
trust cJSON_SetNumberHelper(borrow, untracked)
trust cJSON_SetValuestring(prune o, borrow) -> borrow o
trust cJSON_DeleteItemFromArray(prune, untracked)
trust cJSON_DeleteItemFromObject(prune, borrow)
trust cJSON_DeleteItemFromObjectCaseSensitive(prune, borrow)
trust cJSON_malloc(untracked) -> owned
trust cJSON_free(drop)
trust cJSON_InitHooks(borrow)
trust cJSON_IsInvalid(borrow)
trust cJSON_IsFalse(borrow)
trust cJSON_IsTrue(borrow)
trust cJSON_IsBool(borrow)
trust cJSON_IsNull(borrow)
trust cJSON_IsNumber(borrow)
trust cJSON_IsString(borrow)
trust cJSON_IsArray(borrow)
trust cJSON_IsObject(borrow)
trust cJSON_IsRaw(borrow)
trust cJSON_AddNullToObject(borrow o, borrow) -> borrow o
trust cJSON_AddTrueToObject(borrow o, borrow) -> borrow o
trust cJSON_AddFalseToObject(borrow o, borrow) -> borrow o
trust cJSON_AddObjectToObject(borrow o, borrow) -> borrow o
trust cJSON_AddArrayToObject(borrow o, borrow) -> borrow o
trust cJSON_AddBoolToObject(borrow o, borrow, untracked) -> borrow o
trust cJSON_AddNumberToObject(borrow o, borrow, untracked) -> borrow o
trust cJSON_AddStringToObject(borrow o, borrow, borrow) -> borrow o
trust cJSON_AddRawToObject(borrow o, borrow, borrow) -> borrow o
trust cJSON_CreateStringReference(untracked) -> owned

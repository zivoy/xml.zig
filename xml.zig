// Opaque structure holding the parsed xml document
pub const xml_document = opaque {};
pub const xml_node = opaque {};
pub const xml_attribute = opaque {};

// Internal character sequence representation
pub const xml_string = opaque {};

///Tries to parse the XML fragment in buffer
///
///@param buffer Chunk to parse
///@param length Size of the buffer
///
///@warning `buffer` will be referenced by the document, you may not free it
///    until you free the xml_document
///@warning You have to call xml_document_free after you finished using the
///    document
///
///@return The parsed xml fragment iff parsing was successful, 0 otherwise
pub extern fn xml_parse_document(buffer: [*c]const u8, length: usize) callconv(.c) ?*const xml_document;

///Tries to read an XML document from disk
///
///@param source File that will be read into an xml document. Will be closed
///
///@warning You have to call xml_document_free with free_buffer = true after you
///    finished using the document
///
///@return The parsed xml fragment iff parsing was successful, 0 otherwise
pub extern fn xml_open_document(source: ?*opaque {}) callconv(.c) ?*const xml_document;

///Frees all resources associated with the document. All xml_node and xml_string
///references obtained through the document will be invalidated
///
///@param document xml_document to free
///@param free_buffer iff true the internal buffer supplied via xml_parse_buffer
///    will be freed with the `free` system call
pub extern fn xml_document_free(document: *const xml_document, free_buffer: bool) callconv(.c) void;

///@return xml_node representing the document root
pub extern fn xml_document_root(document: *const xml_document) callconv(.c) ?*const xml_node;

///@return The xml_node's tag name
pub extern fn xml_node_name(node: *const xml_node) callconv(.c) ?*const xml_string;

///@return The xml_node's string content (if available, otherwise NULL)
pub extern fn xml_node_content(node: *const xml_node) callconv(.c) ?*const xml_string;

///@return Number of child nodes
pub extern fn xml_node_children(node: *const xml_node) callconv(.c) usize;

///@return The n-th child or 0 if out of range
pub extern fn xml_node_child(node: *const xml_node, child: usize) callconv(.c) ?*const xml_node;

///@return Number of attribute nodes
pub extern fn xml_node_attributes(node: *const xml_node) callconv(.c) usize;

///@return the n-th attribute name or 0 if out of range
pub extern fn xml_node_attribute_name(node: *const xml_node, attribute: usize) callconv(.c) ?*const xml_string;

///@return the n-th attribute content or 0 if out of range
pub extern fn xml_node_attribute_content(node: *const xml_node, attribute: usize) callconv(.c) ?*const xml_string;

///@return The node described by the path or 0 if child cannot be found
///@warning Each element on the way must be unique
///@warning Last argument must be 0
pub extern fn xml_easy_child(node: *const xml_node, child: [*c]const u8, ...) callconv(.c) ?*const xml_node;

///@return 0-terminated copy of node name
///@warning User must free the result
pub extern fn xml_easy_name(node: *const xml_node) callconv(.c) [*c]const u8;

///@return 0-terminated copy of node content
///@warning User must free the result
pub extern fn xml_easy_content(node: *const xml_node) callconv(.c) [*c]const u8;

///@return Length of the string
pub extern fn xml_string_length(string: ?*const xml_string) callconv(.c) usize;

///Copies the string into the supplied buffer
///
///@warning String will not be 0-terminated
///@warning Will write at most length bytes, even if the string is longer
pub extern fn xml_string_copy(string: ?*const xml_string, buffer: [*]const u8, length: usize) callconv(.c) void;

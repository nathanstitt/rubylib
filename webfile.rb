require 'db'
require 'db/row'


class FileType
    extend DB::Row
    DB_TABLE = 'file_type'
    DB_SEQ = 'file_type_seq'
    db_pk :id
    db_rows :name
    def initialize( var )
	initialize_vars( var )
    end
end

class WebFile 
    extend DB::Row
    DB_TABLE = 'web_file'
    DB_SEQ = 'web_file_seq'
    DB_COLUMN_SPEC = 'web_file.id,web_file.file_type,web_file.name,web_file.location,web_file.bytes,web_file.height,web_file.width'

    db_pk :id
    db_rows :type, :name, :location, :bytes, :height, :width

    def initialize( var )
	initialize_vars( var )
    end

    def type
	if  @tp == nil
	    @tp = FileType.new( @file_type )
	end
	@tp
    end

    def type=(var)
	@tp = var
	DB.instance.exec( 'update web_file set type = ' + var.db_pk.to_s )
    end

end



require 'stringio'

require 'nas/db'
require 'nas/db/row'
require 'nas/image_size'

module NAS

class FileType
    DB_TABLE = 'file_type'
    DB_FIELDS=Array['id','name']
    DB_SEQ = 'file_type_seq'

    include DB::Row


    def initialize( var )
	initialize_vars( var )
    end

    def FileType.find( name )
	res = DB.instance.exec( 'select ' << fields << ' from file_type where name = ' + DB.quote( name ) )
	if res.num_tuples > 0
	    FileType.new( Util.DB2Hash( res, res[0] ) )
	else
	    nil
	end
    end

    def FileType.all
	if ! @all
	    @all = Array.new
	    res = DB.instance.exec( 'select id,name from file_type order by name' )
	    res.each do | tuple |
		@all.push( FileType.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@all
    end
end


class WebFile 
    DB_TABLE = 'web_file'
    DB_SEQ = 'web_file_seq'
    DB_FIELDS = Array['id','file_type','descrip','location','bytes','height','width','present_order']
    include DB::Row

    def initialize( var,type = nil, descrip = nil, orig_name = nil )
	if var.kind_of?( StringIO ) || var.kind_of?( File )  || var.kind_of?( Tempfile )
	    var = handle_new_file( var,type,descrip,orig_name )
	end

	initialize_vars( var )
    end

    def handle_new_file( var, type,  descrip, orig_name )

	h = Hash.new
	contents = var.read
	sz = ImageSize.new( contents )

	h['file_type'] = type.db_pk
	h['present_order'] = 0
	h['descrip'] = descrip

	if sz.get_type != "OTHER"
	    h['width'] = sz.get_width.to_s
	    h['height'] = sz.get_height.to_s
	    ext = '.' + sz.get_type.downcase
	elsif orig_name != nil
	    ext = orig_name[/\.(\w+)$/].to_s
	else
	    ext = ''
	end

	location = LocalConfig::MANAGED_FILES_PATH
	while FileTest.exist?( location )
	    temp_loc = ( rand(99999999) + 100 ).to_s
	    dir = temp_loc.slice!(0..1)
	    temp_loc = dir + '/' + temp_loc
	    location = LocalConfig::MANAGED_FILES_PATH + temp_loc + ext
	end

	begin
	    f = File.new( location, File::CREAT | File::WRONLY )
	rescue
	    Dir.mkdir( LocalConfig::MANAGED_FILES_PATH + dir )
	    retry
	end

	f.write( contents )
	f.close

	h['bytes'] = File.size( location )

	h['location'] = temp_loc + ext
	h
    end


    def urlify( style=nil )
	ret = '<img src="' + LocalConfig::MANAGED_FILES_URL + location + '" border="0" height="' + height.to_s + '"width="' + width.to_s + '"'
	ret += 'class="'  + style + '" ' if style
	if ! descrip.empty?
	    ret += 'alt="' + descrip + '" ' 
	    ret += 'title="' + descrip + '" ' 
	end
	ret += 'align="middle">'

    end

    def get_type
	if ! @tp
	    @tp = FileType.new( @file_type )
	end
	@tp
    end

    def set_type(var)
	@tp = var
	DB.instance.exec( 'update web_file set file_type = ' + var.db_pk.to_s )
    end

    def destroy
	DB.instance.exec( 'delete from web_file where id = ' + db_pk.to_s )
	File.unlink( LocalConfig::MANAGED_FILES_PATH + @location )
    end
end


end # module NAS

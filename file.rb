require 'nas/file_type'

module NAS


    def File.urlify( obj, style=nil )
	ret = "<img src=\"#{LocalConfig::MANAGED_FILES_URL}#{obj.location}\" border=\"0\" height=\"#{obj.height}\" width=\"#{obj.width}\""
	ret += ' class="'  + style + '" ' if style
	if obj.descrip && ! obj.descrip.empty?
	    ret += ' alt="' + obj.descrip + '" ' 
	    ret += ' title="' + obj.descrip + '" ' 
	end
	ret += '>'
    end


class LightWeightWebFile
    attr_reader :height, :width, :location, :descrip
    def initialize( loc,height,width,descrip )
	( @height,@width, @location,@descrip ) = [ height,width,loc,descrip ]
    end

    def light_weight?
	true
    end
    
    def urlify(style=nil)
	File.urlify(self,style)
    end
end


class WebFile 
    DB_TABLE = 'web_file'
    DB_SEQ = 'web_file_seq'
    DB_FIELDS = Array['id','file_type','descrip','location','bytes','height','width','present_order']
    include DB::Row

    def light_weight?
	false
    end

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

	temp_loc = ( rand(99999999) + 100 ).to_s
	dir = temp_loc.slice!(0..1)
	temp_loc = dir + '/' + temp_loc
	location = LocalConfig::MANAGED_FILES_PATH + temp_loc + ext
	while FileTest.exist?( location )
	    temp_loc = ( rand(99999999) + 100 ).to_s
	    dir = temp_loc.slice!(0..1)
	    temp_loc = dir + '/' + temp_loc
	    location = LocalConfig::MANAGED_FILES_PATH + temp_loc + ext
	end
	f = File.new( location, File::CREAT | File::WRONLY )

	f.write( contents )
	f.close

	h['bytes'] = File.size( location )

	h['location'] = temp_loc + ext
	h
    end


    def urlify( style=nil )
	File.urlify(self,style)
    end

    def is_thumbnail?
	@file_type == NAS::WWW::IMG_RGB_THUMBNAIL_T.db_pk
    end

    def is_rgb_medium?
	@file_type == NAS::WWW::IMG_RGB_MEDIUM_T.db_pk
    end

    def get_type
	if ! @tp
	    @tp = NAS::WebFile::Type.new( @file_type )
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

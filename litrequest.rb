require 'nas/dbtables/dbtables'
require 'nas/util'
require 'tempfile'

module NAS

class LitRequest < DBTables::LitRequest


    def initialize( var )
	super( var )
    end


    def destory
	DB.instance.exec("delete from lit_request where id=#{db_pk}")
    end

    def LitRequest.unsent
	ent_indx = field_index('entered_on')
	DB.instance.exec( "select #{fields} from lit_request where sent_on is null" ).each do | tuple |
	    tuple[ ent_indx  ] = Time.at( tuple[ ent_indx  ].to_i )
	    yield LitRequest.new( tuple )
	end
    end

    def LitRequest.print_requests( collection,  printer )

#	file=$stderr
	file=Tempfile.new( 'litlabel' )

	collection.each do | req |
	    has_title = true if req.title && ! req.title.empty?
	    addr_len = 3
	    addr_len += 1 
	    addr_len += req.address.count("\n")

	    if 3 == addr_len
		file.puts
		file.puts
		file.puts req.name
	    elsif 4 == addr_len
		if has_title
		    file.puts req.name
		    file.puts req.title
		else
		    file.puts
		    file.puts req.name
		end
	    else
		file.puts req.name
		file.puts req.title if has_title
	    end
	    file.puts req.address
	    file.puts "#{req.city} #{req.state}, #{req.zip} #{req.country}"
	    file.puts
	    file.puts

	end


	file.close
	printer.output_file( file.path )
	file.unlink


    end

end

end

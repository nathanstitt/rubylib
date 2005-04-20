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
		file.print "\r\n\r\n""
		file.print req.name + "\r\n"
	    elsif 4 == addr_len
		if has_title
		    file.print req.name + "\r\n"
		    file.print req.title + "\r\n"
		else
		    file.print "\r\n"
		    file.print req.name + "\r\n"
		end
	    else
		file.print req.name + "\r\n"
		file.print req.title  + "\r\n" if has_title
	    end
	    file.print req.address + "\r\n"
	    file.print "#{req.city} #{req.state}, #{req.zip} #{req.country}" + "\r\n"
	    file.print "\r\n\r\n""
	end


	file.close
	printer.output_file( file.path )
	file.unlink 


    end

end

end

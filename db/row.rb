require 'db'
require 'db/comma'
require 'error'
require 'www/request'

class DB

module Row

    def db_pk ( pk )
	module_eval <<-"end_eval"

	    def db_pk
                @#{pk}
            end

    	    def db_pk_name 
		:#{pk}.id2name
            end
	    private :db_pk_name
	   
	    def db_pk=(val)
                @#{pk}=val
            end
	    private :db_pk=
	end_eval
    end

    def db_rows(*accessors)

	module_eval "@fields = Array.new"

	for a in accessors 
	    module_eval <<-"end_eval"

	    def #{a.id2name}=(p)
		@#{a}=p
		if ( self.respond_to?( "exec_update", TRUE ) ) 
		    self.exec_update( :a )
		else
		    DB.instance.exec  ( 'update ' + DB_TABLE + ' set ' + :#{a}.id2name + ' = ' + DB.quote( #{a} ) + ' where ' + db_pk_name + ' = ' +  DB.quote( db_pk )  )
		end
		@#{a}
	    end

	    def #{a.id2name}
		@#{a}
	    end

	    def #{"set_db_" + a.id2name}(p)
		@#{a}=p
	    end
	    private :#{"set_db_"+a.id2name}

	    end_eval
	end

        module_eval <<-"end_eval"

	def initialize_vars( val )
	    if val.kind_of?( Hash ) || val.kind_of?( WWW::Req )
		if val.has_key?( db_pk_name )
		    self.hash_initialize( val )
		    self.send( 'db_pk=', val[ db_pk_name ].to_i )
		else
		   self.send( 'db_pk=', self.create_row( val ) )
		end
	    else
		id_initialize( val )
	    end
	end

	def db_fields
	    if  @fields == nil
		@fields = Array.new
		for method in self.private_methods
		    if method[ 0...7 ] == "set_db_"
			@fields.push( method[ 7...method.length ] )
		    end
		end
	    end
	    @fields
	end


	def destroy
	    DB.instance.exec( 'delete from  ' + DB_TABLE + ' where ' + db_pk_name + ' = ' + db_pk )
	end

	def create_row( h )
	    self.hash_initialize( h )
	    sqlstmt = String.new ( 'insert into ' + DB_TABLE + ' ( ' )
	    comma = DB::Comma.new
	    for field in self.db_fields
		sqlstmt += comma + field if h.has_key?( field )
	    end
	    comma.reset
	    sqlstmt += " ) values ( "
	    for field in self.db_fields
		sqlstmt += comma + DB.quote( self.send( field ) ) if h.has_key?( field )
	    end
	    sqlstmt += ' )'
	    DB.instance.insert( sqlstmt,DB_SEQ ).to_i
	end
	protected :create_row

	def hash_initialize( h )
	    found_all = true
	    for field in self.db_fields
		if h.has_key?( field )
		    if  h[ field ].kind_of? Array
			self.send( "set_db_"+field, h[ field ].at(0) )
		    else
			self.send( "set_db_"+field, h[ field ] )
		    end
		else
		    found_all = false
		end
	    end
	    found_all
	end
	protected :hash_initialize

	def id_initialize( id )
	    self.send( "db_pk=", id.to_i )
	    sqlstmt = String.new( 'select ' )
	    comma = DB::Comma.new
	    for field in self.db_fields
		sqlstmt << comma.to_s <<  DB_TABLE << '.' << field
	    end
	    sqlstmt << ' from ' << DB_TABLE << ' where ' << db_pk_name << ' = ' << DB.quote( id )
	    res = DB.instance.exec( sqlstmt )
	    if res.result.size == 0
		raise Error.new('Database Query Failed',sqlstmt )
	    else
		ret = true
		row=res.result[0]
		i=0
		for field in self.db_fields
		    if  row[i] != nil
			self.send( "set_db_"+field, row[ i ].send( DB.type( res.type( i ) ) )  )
		    end
		    i+=1
		end
		true
	    end
	end
	protected :id_initialize

	end_eval
    end
end

end

__END__

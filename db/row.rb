require 'db'
require 'db/comma'
require 'error'
require 'www/request'

class DB

    module Row

	def Row.append_features( obj )
	    for field in obj::DB_FIELDS.slice(1..obj::DB_FIELDS.length)
	
		module_eval <<-"end_eval"
		
		def #{field}
		    @#{field}
		end

		def #{field}=(val)
		    @#{field}=val
		    DB.instance.exec( 'update ' << table << ' set #{field}  = ' << DB.quote( val ) << ' where ' << db_pk_name << ' = ' <<  DB.quote( db_pk )  )
		end


		def #{"set_db_" + field}(val)
		    @#{field}=val
		end
		private :#{"set_db_" + field}


		end_eval
	    end
	    
	    module_eval <<-"end_eval"

	    def obj.fields( skip_first=false )
		first = true
		s = String.new("")
		for field in #{obj}::DB_FIELDS
		    if first
			first=false
			if ! skip_first
			    s << #{obj}::DB_TABLE << '.' << field 
			end
		    else
			s << ',' << #{obj}::DB_TABLE << '.' << field 
		    end
		end
		s
	    end

	    end_eval

	    super
	end

	def table
	     self.type::DB_TABLE
	end

	def fields( skip_first=false )
	    first = true
	    s = String.new("")
	    for field in self.type::DB_FIELDS
		if first
		    first=false
		    if ! skip_first
			s << self.type::DB_TABLE << '.' << field 
		    end
		else
		    s << ',' << self.type::DB_TABLE << '.' << field 
		end
	    end
	    s
	end

	def destroy
	    DB.instance.exec( 'delete from  ' << self.type::DB_TABLE << ' where ' << db_pk_name << ' = ' << db_pk.to_s )
	end
	protected :destroy

	def initialize_vars( val )
	    if val.kind_of?( Hash ) || val.kind_of?( WWW::Req )
		if val.has_key?( db_pk_name )
		    hash_initialize( val )
		    self.send( 'db_pk=', val[ db_pk_name ].to_i )
		else
		    self.send( 'db_pk=', self.create_row( val ) )
		end
	    else
		id_initialize( val )
	    end
	end
	protected :initialize_vars

	def db_pk
	    f = self.type::DB_FIELDS.first
	    @f
	end


	def db_pk_name 
	    self.type::DB_FIELDS.first
	end

	def db_pk=(val)
	    f = self.type::DB_FIELDS.first
	    @f=val
	end
	private :db_pk=
	
	def ==( o )
	    puts 'Comparing: ' << o.type.to_s << ' to ' << self.type.to_s << ' ' << db_pk.to_s << ' == ' << o.db_pk.to_s 	    if ( o )
	    if o && o.is_a?( self.type ) && ( db_pk == o.db_pk )
		true
	    else
		false
	    end
	end

	def create_row( h )
	    self.hash_initialize( h )
	    sqlstmt = String.new ( 'insert into ' + self.type::DB_TABLE + ' ( ' )
	    comma = DB::Comma.new
	    for field in self.type::DB_FIELDS
		sqlstmt += comma + field if h.has_key?( field )
	    end
	    comma.reset
	    sqlstmt += " ) values ( "
	    for field in self.type::DB_FIELDS
		sqlstmt += comma + DB.quote( self.send( field ) ) if h.has_key?( field )
	    end
	    sqlstmt += ' )'
	    DB.instance.insert( sqlstmt,self.type::DB_SEQ ).to_i
	end
	protected :create_row

	def hash_initialize( h )
	    found_all = true
	    for field in self.type::DB_FIELDS.slice(1..self.type::DB_FIELDS.length)
		if h.has_key?( field )
		    if  h[ field ].kind_of? Array
			self.send( "set_db_"+field, h[ field ].first )
		    else
			self.send( "set_db_"<<field, h[ field ] )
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
	    for field in self.type::DB_FIELDS.slice(1..self.type::DB_FIELDS.length)
		sqlstmt << comma.to_s << self.type::DB_TABLE << '.' << field
	    end
	    sqlstmt << ' from ' << self.type::DB_TABLE << ' where ' << db_pk_name << ' = ' << DB.quote( id )
	    res = DB.instance.exec( sqlstmt )
	    if res.status != DB::TUPLES_OK
		raise Error.new('Database Query Failed',sqlstmt )
	    else
		row=res.result[0]
		i=0
		for field in self.type::DB_FIELDS.slice(1..self.type::DB_FIELDS.length)
		    if  row[i] != nil
			self.send( "set_db_" + field, row[ i ].send( DB.type( res.type( i ) ) )  )
		    end
		    i+=1
		end
		true
	    end
	end
	protected :id_initialize

end # module Row

end # class DB

__END__

require 'nas/db'
require 'nas/util'
require 'nas/db/comma'
require 'nas/error'
require 'nas/www/request'

module NAS

class DB

    module Row

	def Row.append_features( obj )
	    for field in obj::DB_FIELDS.slice(1..obj::DB_FIELDS.length)
		if field=~/TIME/
		    field = field.gsub(/TIME/,'')
		end
		module_eval <<-"end_eval"

		def #{field}
		    @#{field}
		end

		def #{field}=(val)
		    @#{field}=val
		    DB.instance.exec( 'update ' + table + ' set #{field}  = ' + DB.quote( val ) + ' where ' + db_pk_name + ' = ' +  DB.quote( db_pk )  )
		end


		def #{"set_db_" + field}(val)
		    @#{field}=val
		end
		private :#{"set_db_" + field}


		end_eval
	    end
	    
	    module_eval <<-"end_eval"

	    def obj.fields( skip_first=false )
		comma = Comma.new
		sqlstmt = String.new
		for field in #{obj}::DB_FIELDS

		    if field=~/TIME/
			field = DB.epoch( field.gsub(/TIME/,'') )
		    else
			field = #{obj}::DB_TABLE + '.' + field
		    end
		    if ( ! comma.printed? ) && ( skip_first )
			skip_first = false
		    else
			sqlstmt += comma.to_s + field
		    end
		end
		sqlstmt
	    end

	    def obj.find_matching( h )
		sql = 'select ' + fields + ' from ' + #{obj}::DB_TABLE + ' where ' 
		num = 0
		h.each{ |k,v|
#		    next if v.is_a?(String) && v.empty?
		    sql+=' and ' if num>0
		    num += 1
		    sql << #{obj}::DB_TABLE << '.' << k.to_s << ' = ' << DB.quote( v )
		}
#		return nil if 0==num
		res =  DB.instance.exec( sql )
		if res.num_tuples > 0
		    #{obj}.new( Util.DB2Hash( res, res[0] ) )
		else
		    nil
		end
	    end

	    end_eval

	    super
	end

	def table
	     self.class::DB_TABLE
	end

	def fields( skip_first=false )
	    self.class.fields( skip_first )
	end

	def destroy
	    DB.instance.exec( 'delete from  ' + self.class::DB_TABLE + ' where ' + db_pk_name + ' = ' + db_pk.to_s )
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
	    f = self.class::DB_FIELDS.first
	    @f
	end


	def db_pk_name 
	    self.class::DB_FIELDS.first
	end

	def db_pk=(val)
	    f = self.class::DB_FIELDS.first
	    @f=val
	end
	private :db_pk=
	
	def ==( o )
	    if o && o.is_a?( self.class ) && ( db_pk == o.db_pk )
		true
	    else
		false
	    end
	end

	def create_row( h )
	    self.hash_initialize( h )
	    sqlstmt = String.new( 'insert into ' + self.class::DB_TABLE + ' ( ' )
	    comma = DB::Comma.new
	    for field in self.class::DB_FIELDS
		if field=~/TIME/
		    field = field.gsub(/TIME/,'')
		end
		sqlstmt += comma + field if h.has_key?( field ) && self.send( field )
	    end
	    comma.reset
	    sqlstmt += " ) values ( "
	    for field in self.class::DB_FIELDS
		if field=~/TIME/
		    field = field.gsub(/TIME/,'')
		end
		sqlstmt += comma + DB.quote( self.send( field ) ) if h.has_key?( field ) && self.send( field )
	    end
	    sqlstmt += ' )'
$stderr.puts 'ROW ' + sqlstmt + ' : ' + self.class::DB_SEQ 
	    DB.instance.insert( sqlstmt,self.class::DB_SEQ ).to_i
	end
	protected :create_row

	def hash_initialize( h )
	    found_all = true

	    for field in self.class::DB_FIELDS.slice(1..self.class::DB_FIELDS.length)
		if field=~/TIME/
		    field = field.gsub(/TIME/,'')
		end
		if h.has_key?( field )
		    if  h[ field ].kind_of? Array
			self.send( "set_db_"+field, h[ field ].first )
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
	    sqlstmt = 'select ' + fields(true) + ' from ' + self.class::DB_TABLE + ' where ' + db_pk_name + ' = ' + DB.quote( id )
	    res = DB.instance.exec( sqlstmt )
	    if res.status != PGresult::TUPLES_OK || res.num_tuples == 0
		raise Error.new('Database Query Failed',sqlstmt )
	    else
		row=res.result.first
		i=0
		for field in self.class::DB_FIELDS.slice(1..self.class::DB_FIELDS.length)
		    if field=~/TIME/
			field = field.gsub(/TIME/,'')
		    end
		    if  row[i] != nil
			self.send( "set_db_" + field, DB.convert( res.type( i ), row[ i ] ) )
		    end
		    i+=1
		end
		true
	    end
	end
	protected :id_initialize

end # module Row

end # class DB

end # module NAS
__END__

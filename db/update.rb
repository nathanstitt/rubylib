require 'nas/db'
require 'nas/db/comma'
require 'nas/xbase/XBase'
require 'tempfile'

module NAS
class DB
module Update

class UpdateBase
    RENAME_COLS = Hash.new

    METHODS = [ :get_files, :insert_dbf, :unlink_temp_files, :custom_sql ]

    def do( *methods )
	if methods.include? :insert_dbf
	    methods.unshift( :get_files ) if ! methods.include? :get_files
	    methods.push( :unlink_temp_files ) if ! methods.include? :unlink_temp_files
	end
	methods = METHODS if methods.empty?
	for meth in methods
	    method( meth ).call{ | ret | yield ret }
	end

    end 
    

    def custom_sql
	for meth_name in ['sql_pre_process','sql_update','sql_insert','sql_finish']
	    if self.methods.include? meth_name
		self.method( meth_name ).call do | sql |
		    success = true
		    msg = "Performing #{meth_name} - "
		    begin
			DB.instance.exec( sql )
		    rescue PGError
			msg += "Failed\n#{sql} failed with error:\n#{$!}"
			success = false
		    end
		    msg+= "OK\n" if success
		    yield [ success, msg ]
		end
	    end
	    DB.instance.exec('VACUUM ANALYZE')
	end
    end

    def rename_dbf_columns
	RENAME_COLS
    end

    def get_files
	for datum in files
	    success = true
	    file = "/tmp/#{datum[1]}-#{rand(1000).to_s}.dbf"
	    msg = "Retrieved http://#{NAS::LocalConfig::SBT_SERVER}/#{datum[0]} - "
	    datum.push( file )
	    command = "wget --quiet  'http://#{NAS::LocalConfig::SBT_SERVER}/#{datum[0]}' -O #{file}"
	    res = system(command)
	    if res
		msg+= "OK\n"
	    else
		success = false
		msg += "Failed.  Command was: #{command}\n"
	    end
	    yield [ success, msg ]
	end
    end

    def insert_dbf
	for datum in files
	    msg="Dropping table #{datum[1]}"
	    success=true
	    begin
		DB.instance.exec("drop table #{datum[1]}" )
	    rescue PGError
		msg += "\n#{DB.instance.last_sql}\nFailed"
		success=false
	    end
	    yield [success,msg]

	    sql = "create table #{datum[1]} (\n"
	    comma = DB::Comma.new
	    dbf = XBase.new( datum[2] )
	    rename = rename_dbf_columns[ datum[1] ]
	    fields = Array.new
	    dbf.each_field do | type,name |
		name = rename[name] if ( rename && rename.has_key?(name) )
		sql += "    #{comma.to_s}#{name} #{type}\n"
		fields.push( name )
	    end
	    sql+=")"

	    msg="Creating table #{datum[1]}"
	    success=true
	    begin
		DB.instance.exec( sql )
	    rescue PGError
		msg += "\n#{DB.instance.last_sql}\nFailed"
		success=false
	    end
	    yield [success,msg]

	    num=1
	    total = dbf.size.to_s
	    dbf.each_row{ | row |
		comma.reset
		msg='inserting row ' + num.to_s + ' / ' + total + ' into ' + datum[1]
		sql = "insert into #{datum[1]} ( "
		fields.each{ | f| sql+= comma.to_s + f }
		sql+=") values ("
		comma.reset
		row.each{ |field| sql+= comma.to_s+DB.quote(field) }
		sql+=')'
		success=true
		begin
		    DB.instance.exec( sql )
		rescue PGError
		    msg += "#{DB.instance.last_sql}\nFailed"
		    success=false
		end
		num+=1
		yield [success,msg]
	    }
	end
    end

    def unlink_temp_files
	for datum in files
	    msg = "Removing temporary dbf file for #{datum[1]} - "
	    success = true
	    begin
		File.unlink(datum[2])
	    rescue Errno::ENOENT
		msg += "Failed Removal of #{datum[2]} #{$!.to_s}"
		success=false
	    end
	    msg += 'OK' if success
	    yield [ success,msg ]
	end
    end


end # class Base



    


end # module Update
end # class DB
end # module NAS

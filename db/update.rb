require 'nas/db'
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
	    file = Tempfile.new("afile")
	    msg = "Retrieved http://#{NAS::LocalConfig::SBT_SERVER}/#{datum[0]} - "
	    datum.push( file )
	    command = "wget --quiet  'http://#{NAS::LocalConfig::SBT_SERVER}/#{datum[0]}' -O #{file.path}"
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
	    success = true
	    msg="Inserting #{datum[1]} - "
	    command = "dbf2pg -d #{NAS::LocalConfig::DB::DB} -c "
	    cols = rename_dbf_columns[ datum[1] ]
	    if cols
		command += '-s '
		cols.each{ | k,v | command += k + '=' + v + ' '}
	    end
	    command += "-t #{datum[1]} #{datum[2].path} "
puts command
	    res = `#{command}`
	    begin
		val = DB.instance.singleval("select count(*) from #{datum[1]}")
	    rescue PGError
		msg += "Failed - #{command}\n"
		success=false
	    end
	    if success && ( ! val || val.to_i < 1 )
		msg += "#{command}\nFailed: #{res}\n"
		success=false
	    else
		msg+= "OK\n"
	    end
	    yield [success,msg]	    
	end
    end

    def unlink_temp_files
	for datum in files
	    msg = "Removing temporary dbf file for #{datum[1]} - "
	    success = true
	    begin
		datum[2].unlink
	    rescue Errno::ENOENT
		msg += "Failed Removal of #{datum[2].path} #{$!.to_s}"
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

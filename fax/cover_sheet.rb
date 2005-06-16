require 'nas/local_config'

module NAS

class Fax

class CoverSheet

    def initialize( fax )
	@fax=fax
    end

    def save_to( file_name )
	f=File.open( "#{NAS::LocalConfig::NAS_LIB_ROOT}fax/cover-template.ps" )
	contents=String.new
	f.each{ | line | contents += line }
	f.close
	contents.gsub!( /XXXFAXNUMXXX/, @fax.fax_number.to_s )
	contents.gsub!( /XXXTOXXX/, @fax.to_name.to_s )
	contents.gsub!( /XXXCOMPANYXXX/, @fax.to_company.to_s )
	contents.gsub!( /XXXFROMXXX/, @fax.from_name.to_s )
	contents.gsub!( /XXXDATEXXX/, Time.new.strftime('%a, %b %d %Y') )
	contents.gsub!( /XXXPAGESXXX/, (@fax.page_count+1).to_s )
	comments=String.new
	raw_comments = @fax.comments.to_s.gsub(/\t/,"     ").gsub(/.{1,50}(?:\s|\Z)/){($& + 5.chr).gsub(/\n\005/,"\n").gsub(/\005/,"\n") }
	xcord = 675
	raw_comments.each_line do | line | 
	    line=line.chomp.gsub(/\(/,'\(' ).gsub(/\)/,'\)')
	    comments+=<<EOT
% TEXT
NP
0 SG
   GS
      1 W
	   66 #{xcord} M
      GS
            0 SG
            /Courier-Bold FF [20 0 0 -20 0 0] MS
            (#{line}) SH
      GR
   GR
EOT
xcord+=20

	end
	contents.gsub!( /XXXNOTESXXX/, comments )

    dest = File.open( file_name,'w' )
    dest.write( contents )
    dest.close

    end
end


end # Fax

end # NAS

require 'nas/pdf'
require 'nas/db'
require 'nas/rmail'
require 'net/smtp'
require 'nas/nntp'
require 'base64'

module NAS

module INV

class ReorderReport < NAS::PDF


    def ReorderReport.post_to_nntp
	
	report = ReorderReport.new( Time.now-(86400*5)  ,Time.now )


	from="#{NAS::LocalConfig::LOCATION_NAME} <#{NAS::LocalConfig::LOCATION_EMAIL}>"
	msg=RMail::Message.new
	msg.header.from=from
        msg.header.add( 'Newsgroups','allmed.reports.reorder' )
	msg.header.subject=report.message_subject
	a=RMail::Message.new
	a.header.add('Content-Type', 'text/html')
	a.body=report.HTMLsummary
	msg.add_part(a)

	b=RMail::Message.new
	b.header.add('Content-Transfer-Encoding','base64')
	b.header.add('Content-Type', 'application/pdf',nil,'name'=>"report" )
	b.header.add('Content-Disposition', 'attachment',nil, 'filename'=>"report.pdf" )
	b.body=report.encodedPDF
	msg.add_part(b)

	nntp = NAS::Net::NNTP.new( NAS::LocalConfig::NNTP_REPORTS_SERVER )
	res = nntp.post( msg.to_s )
	if res[0..2] == '240'
	    return nil
	else
	    return res
	end
    end

    def Header
	SetY( 5 )
	self.SetLargeFont
	Cell( 0, 5, "Reorder Report for #{date_str}", 0, 1, 'C' )
    end

    def display
	file = "/tmp/reorder-#{$$}.pdf"
	Output( file )
	`xpdf #{file}`
	File.unlink( file )
    end

    def initialize( from=nil,to=nil )
	from=Time.now if @from.nil?
	@from=from
	to=Time.now if @to.nil?
	@to=to
	super('P','mm','Letter')
	SetLeftMargin( 5 )
	SetFont('helvetica', '', 8);
	AddPage()
	header = ['Supp', 'VPart', 'Item', 'Description','U/M','OnHnd','OnOrd','Aloc' ]
	sql=<<-EOS
	select supplier,vpartno,item,descrip2,unitmeasre,round(onhand),round(onorder),round(aloc) from arinvt where isbn not like '%x%' and 
	    ( sbt_date(ldate) >= '#{from.strftime('%Y-%m-%d')}' and sbt_date(ldate) <= '#{to.strftime('%Y-%m-%d')}' )
	     or
     	    ( sbt_date(lastordr) >= '#{from.strftime('%Y-%m-%d')}' and sbt_date(lastordr) <= '#{to.strftime('%Y-%m-%d')}' )
	     and
	     ( ( (onhand+onorder)-aloc ) < orderpt )
        order by supplier
        EOS
 	@query=NAS::DB.instance.exec( sql )
	@date=Time.new - 86400
	DrawTable( header,  [ 15, 25, 25, 95,15,10,10,10 ], @query )
	@curvend=''
    end

    def date_str
	if @from == @to
	    @from.strftime('%Y-%m-%d')
	else
	    @from.strftime('%Y-%m-%d') +' to '+ @to.strftime('%Y-%m-%d')
	end
    end

    def draw_cell( txt, column_num )
	 if  0 == column_num
	     if  @curvend == txt
		 Cell(  column_width(column_num ), 4, '', 'LR', 0, 'C', 1 )
		 @newvend=false
		 return
	     else
		 @newvend=true
	     end
	     @curvend = txt
	 end
	if @newvend
	    line='LRT'
	else
	    line='LR'
	end
	if 4 == column_num
	    Cell( column_width( column_num ), 4, txt, line, 0, 'C', 1 )
	elsif column_num>4
 	    Cell( column_width( column_num ), 4, txt, line, 0, 'R', 1 )
	else
	    Cell( column_width( column_num ), 4, txt, line, 0, 'L', 1 )
	end
    end

    def suggest_break_downs( code )
	sql="select item,unitmeasre,round(onhand),round(orderpt) from arinvt where "
	case code[/.$/]
	when 'A'
	    sql+="item=#{NAS::DB.quote(code+'B')} or item=#{NAS::DB.quote(code+'C')}"
	when 'B'
	    sql+="item=#{NAS::DB.quote(code+'C')}"
	when 'C'
	    return
	else
	    sql+="item=#{NAS::DB.quote(code+'A')} or item=#{NAS::DB.quote(code+'B')} or item=#{NAS::DB.quote(code+'C')}"
	end
	found=''
	comma=NAS::Util::AllButFirst.new( ', ' )
	res = NAS::DB.instance.exec( sql )
	res.each do | row |
	    extra=row[3].to_i - row[2].to_i
	    if extra > 0
		found += "#{comma}#{row[0]} ( #{row[1]} ) has #{extra}"
	    end
	end
	if ! found.empty?
	    SetFont('helvetica', 'I', 8);
	    Cell( 40, 5,'','L', 0 ,'L',1)
	    Cell( table_width-40, 5, "The following item(s) may satisfy; #{found}", 'R', 1, 'L', 1 )
	    SetFont('helvetica', '', 8);
	end
    end

    def draw_row( row )
	super( row )
	suggest_break_downs( row[ 2 ] )
    end


    def set_header_style
	SetFillColor(70,70,70)
	SetTextColor(255)
    end

    def message_subject
	"#{@date.strftime("%Y-%m-%d")} #{@query.num_tuples} Items"
    end

    def encodedPDF
	Base64.encode64(self.Output)
    end


    def HTMLsummary
	<<EOT
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<html>
  <head>
    <meta http-equiv="Content-Type" content="text/html;charset=ISO-8859-1">
    <title>Re-Order report for #{@date.strftime("%a, %b %d %Y")}</title>
  </head>
  <body text="#000000" bgcolor="#ffffff">
    <center>
      <h3>Re-Order report for #{@date.strftime("%a, %b %d %Y")}</h3>
      <br>
      #{@query.num_tuples} Items
    </center>
  </body>
</html>
EOT
    end
end


end # INV

end # NAS

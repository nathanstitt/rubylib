
require 'nas/pdf'
require 'nas/inv/sale'
require 'nas/www/cgi'
require 'nas/payment'
require 'nas/inv/sales_summary'
require 'nas/inv/sale_sku_return'
require 'nas/inv/sku_summary'
require 'nas/daily_receipts'

module NAS


module INV

class SalesPDF < NAS::PDF
    def draw_cell( txt, column_num )
	if column_num == 2
	    super( txt,column_num,'C' )
	else
	    super( txt,column_num )
	end
    end
end

class SalesReport


   

    def date_str
	if @ending
	    "#{@begining.strftime('%d %b, %Y')} - #{@ending.strftime('%d %b, %Y')}"
	else
	    @begining.strftime('%d %b, %Y')
	end
    end

    def title
	'Sales Report for ' + LocalConfig::LOCATION_NAME
    end

    def initialize( begining, ending=nil )
	@begining = begining
	if ending.nil?
	    @receipt = DailyReceipt.find_on_date( begining )
	    @sales=NAS::INV::Sale.find_on_date( begining )
	    @returns =  INV::SaleSKUReturn.find_on_date( begining )
	else
	    @receipt = DailyReceipt.find_between_dates( begining, ending )
	    @sales=NAS::INV::Sale.find_between_dates( begining, ending )
	    @returns =  INV::SaleSKUReturn.find_between_dates( begining, ending )

	    @ending = ending
	end

	@sales_summary = INV::SalesSummary.new( @sales )
	@returns_summary = INV::SKUSummary.new( Array.new )

	for ret in @returns
	    @returns_summary.add_sku( ret.sale_sku )
	end
    end


    def html
ret=<<EOT
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<html>
  <head>
    <meta http-equiv="Content-Type" content="text/html;charset=ISO-8859-1">
	    <title>#{date_str} #{title}</title>
  </head>
  <body text="#000000" bgcolor="#ffffff">
    <center>
      <h3>#{total_sales.pretty_s} Total Sales<br>#{date_str} #{title}</h3>
      <table width="100%">
	<tr>
	    <td align="center" valign="top">
	      <strong>Days Receipts</strong>
EOT
if @receipt
ret+=<<EOT
	      <table border="1">
		  <tr><th>Type</th><th>Amount</th></tr>
		  <tr><td>Check</td><td align="right">#{@receipt.checks.to_s}</td></tr>
		  <tr><td>Cash</td><td align="right">#{@receipt.cash.to_s}</td></tr>
		  <tr><td>Credit Cards</td><td align="right">#{@receipt.credit_cards.to_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{@receipt.total.to_s}</td></tr>
	      </table>
EOT
else
    ret+="<br>No Totals entered"
end
ret+=<<EOT
	    </td>
	    <td align="center" valign="top">
	      <strong>Point of Sale record</strong>
	      <table border="1">
		  <tr><th>Type</th><th>Amount</th></tr>
		  <tr><td>Check</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::Check).pretty_s}</td></tr>
		  <tr><td>Cash</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::Cash).pretty_s}</td></tr>
		  <tr><td>Credit Cards</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::CreditCard).pretty_s}</td></tr>
		  <tr><td>Billing</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::BillingAcct).pretty_s}</td></tr>
		  <tr><td>Gift Certificate</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::GiftCertificate).pretty_s}</td></tr>
		  <tr><td>SubTotal</td><td align="right">#{@sales_summary.subtotal.pretty_s}</td></tr>
		  <tr><td>Tax</td><td align="right">#{@sales_summary.tax_collected.pretty_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{@sales_summary.total.pretty_s}</td></tr>
		  <tr><td>Returned</td><td align="right">-#{@returns_summary.subtotal.pretty_s}</td></tr>
		  <tr><td>Returned Tax</td><td align="right">-#{@returns_summary.tax.pretty_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{total_sales.pretty_s}</td></tr>
	      </table>
	    </td>
	  </tr>
      </table>
    </center>
  </body>
</html>
EOT
    end



    def total_sales
	(@sales_summary.total-@returns_summary.total)
    end

    def pdf( filename=nil )
	pdf=SalesPDF.new

	pdf.AddPage
	pdf.AddBookMark( 'Totals' )
	pdf.SetXLargeFont
	pdf.Cell( 0, 6, date_str, 0, 1, 'C' )
	pdf.Cell( 0, 6, title, 0, 1, 'C' )
	pdf.SetLargeFont
	pdf.Ln
	if @receipt
	    pdf.Cell( 0, 5,'Days Receipts',0,1,'C')
	    coll=Array[ 
		[ 'Check', @receipt.checks ],
		[ 'Cash', @receipt.cash ],
		[ 'Credit Cards', @receipt.credit_cards ],
		[ 'Total Amount', @receipt.total ]
	    ]
	    pdf.SetX( 65 )
	    pdf.DrawTable( ['Type','Amount'],[50,30],coll )
	else
	    pdf.Cell(  0, 5,"Day Was not closed out properly!",0,1,'C')
	    pdf.Cell(  0, 5,"No End-of-Day totals were entered!",0,1,'C')
	end
	pdf.Ln
	pdf.Cell( 0, 5,'Program Recorded',0,1,'C')
	coll=Array[ 
	    [ 'Check', @sales_summary.amount_of_type( Payment::Method::Check).pretty_s ],
	    [ 'Cash', @sales_summary.amount_of_type( Payment::Method::Cash).pretty_s ],
	    [ 'Credit Cards', @sales_summary.amount_of_type( Payment::Method::CreditCard ).pretty_s ],
	    [ 'Billing', @sales_summary.amount_of_type( Payment::Method::BillingAcct ).pretty_s ],
	    [ 'Gift Certificate', @sales_summary.amount_of_type( Payment::Method::GiftCertificate ).pretty_s ],
	    [ 'Tax', @sales_summary.tax_collected.pretty_s ],
	    [ 'Total', @sales_summary.subtotal.pretty_s ],
	    [ 'Returned', @returns_summary.subtotal.pretty_s ],
	    [ 'Returned Tax', @returns_summary.tax.pretty_s ],
	    [ 'Total Amount', total_sales.pretty_s ],
	]
	pdf.SetX( 65 )
	pdf.DrawTable( ['Type','Amount'],[50,30],coll )

	pdf.AddPage
	pdf.AddBookMark( 'Sales' )
	pdf.SetFixedFont
	for sale in @sales
	    layout_sale( pdf, sale )
	end

	if ! @returns.empty?
	    pdf.AddPage
	    pdf.AddBookMark( 'Returns' )
	    coll=Array.new
	    pdf.Cell(0,5,'Returns', 0, 1, 'C' )
	    pdf.Ln
	    @returns.each{ | ret | 
		sku = ret.sale_sku
		sale = sku.sale
		pdf.Cell( 20,5,'Reason:', 1, 0, 'L' )
		pdf.Cell( 140,5, ret.reason, 1, 1 )
		pdf.Cell( 15,5,'Ret: ', 'TBL', 0, 'L' )
		pdf.Cell( 35,5,ret.occured.strftime('%I:%M%p %Y-%m-%d'), 'TBR', 0, 'R' )
		pdf.Cell( 20,5,'Orig Sale: ', 'TBL', 0, 'L' )
		pdf.Cell( 50,5, "#{sale.db_pk} #{sale.occured.strftime('%I:%M%p %Y-%m-%d')}", 'TBR', 0, 'R' )
		pdf.Cell( 15,5, "Amt: ",'TBL', 0, 'L' )
		pdf.Cell( 25,5, sku.price.pretty_s, 'TBR', 1, 'R' )
		pdf.Cell( 25,5, sku.code, 1, 0, 'L' )
		pdf.Cell( 135,5, sku.descrip, 1, 1, 'L' )
		pdf.Ln
	    }
	end

	pdf.Output( filename )
    end

    def layout_sale( pdf, sale )
	pdf.SetStdFont
	pdf.DrawTable( ['Code','Description','U/M','Price','Disc','Price','Qty','Total'],[ 30,70,20,15,15,15,15,15 ],sale.skus )
	pdf.SetX( 20 )
	pdf.SetLargeFont
	pdf.Cell( 20, 5, sale.db_pk.to_s, 1, 0,'C' )
	pdf.Cell( 40, 5, sale.occured.strftime('%I:%M%p %Y-%m-%d'), 1, 0,'C' )
	pdf.Cell( 25, 5, '', 1, 0, 'C' )
#	pdf.Cell( 25, 5, sale.customer.code, 1, 0, 'C' )
	pdf.Cell( 10, 5, 'Tax: ', 'TBL', 0, 'L' )
	pdf.Cell( 20, 5, sale.tax.pretty_s, 'TBR', 0, 'R' )
	pdf.Cell( 10, 5, 'Total: ', 'TBL', 0, 'L' )
	pdf.Cell( 45, 5, sale.total.pretty_s, 'TBR', 1, 'R' )
	sale.payments.each do | payment |
	    pdf.SetX( 20 )
	    pdf.Cell( 20, 5, 'REF#', 'TBL', 0,'L' )
	    pdf.Cell( 40, 5, payment.transaction_id, 'TBR', 0,'C' )
	    
	    pdf.Cell( 25, 5, payment.name_of, 'TBL', 0,'L' )
	    pdf.Cell( 30, 5, payment.amount.pretty_s, 'TBR', 0,'R' )
	    pdf.Cell( 25, 5, 'Chng:', 'TBL', 0,'L' )
	    pdf.Cell( 30, 5, payment.change.pretty_s, 'TBR', 1, 'R' )
	end
	pdf.SetX( 0 )
	pdf.SetY( pdf.GetY + 5 )
    end


end


end # module INV

end # module NAS


//
//  Shorthand.swift
//  SPML


// Bogus types just used to create function signatures:
   
public enum WhitespaceType
{
   case  whitespace
}

public enum PunctType
{
   case punctuation
}

public enum IDType
{
   case id
}

public enum WordType
{
   case word
}

public enum IntPatType
{
   case integer
}

public enum FloatPatType
{
   case floatingPoint
}

extension Pattern
{
////-----------------------------------------------------------------------------
////
//// The following are a set of facade functions
//// that (somewhat) mimic the Swift RegexBuilder
//// DSL pattern matching statements.
//
//   
//   // Match single character:
//   
//   @inline(__always) open func one
//   (
//      _ ch        :Character,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         c(
//            ch,
//            tail
//         )
//   }
//  
//   @inline(__always) open func peek
//   (
//      _ ch        :Character,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekChar(
//            ch,
//            tail
//         )
//   }
//   
//   @inline(__always) open func one
//   (
//      _ ch        :Character,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         c(
//            ch,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//  
//   @inline(__always) open func peek
//   (
//      _ ch        :Character,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekChar(
//            ch,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   // Match between n and m characters:
//   
//   @inline(__always) open func nTom
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomChar(
//         ch,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomChar(
//         ch,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//
//   
//   // Optionally match a character:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOneChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOneChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOneChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOneChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//
//   
//   // Match zero or more characters:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrMoreChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrMoreChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrMoreChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrMoreChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   // Match one or more characters:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return oneOrMoreChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekOneOrMoreChar(
//         ch,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return oneOrMoreChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekOneOrMoreChar(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   // Match single character, case insensitive:
//   
//   @inline(__always) open func onei
//   (
//      _ ch           :Character,
//       _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         ci(
//            ch,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekOnei
//   (
//      _ ch           :Character,
//       _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekChari(
//            ch,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func onei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         ci(
//            ch,
//            capture        :&capture,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekOnei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekChari(
//            ch,
//            capture        :&capture,
//            tail
//         )
//   }
//   
//
//   // Match between n and m characters, case insensitive:
//   
//   @inline(__always) open func nTomi
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomChari(
//         ch,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peeknTomi
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomChari(
//         ch,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTomi
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomChari(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//    
//   @inline(__always) open func peeknTomi
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomChari(
//         ch,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n:n,
//         m:m,
//         tail
//      )
//   }
//   
//
//   
//   // Optionally match a character, case insensitive:
//   
//   @inline(__always) open func zeroOrOnei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneChari(
//            ch,
//            howAggressive  :howAggressive,
//           tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOnei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneChari(
//            ch,
//            howAggressive  :howAggressive,
//           tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOnei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//           tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOnei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//           tail
//         )
//   }
//   
//   // Match zero or more characters, case insensitive:
//   
//   @inline(__always) open func zeroOrMorei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreChari(
//            ch,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMorei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreChari(
//            ch,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMorei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   @inline(__always) open func peekZeroOrMorei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Match one or more characters, case insensitive:
//   
//   @inline(__always) open func oneOrMorei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreChari(
//            ch,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekOneOrMorei
//   (
//      _ ch           :Character,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreChari(
//            ch,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMorei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//  
//   @inline(__always) open func peekOneOrMorei
//   (
//      _ ch           :Character,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreChari(
//            ch,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   // Match single string:
//   
//   @inline(__always) open func one
//   (
//      _ str       :String,
//      _ tail:     PatClosure = {true}
//   )->Bool
//   {
//      return
//         s(
//            str,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peek
//   (
//      _ str       :String,
//      _ tail:     PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekStr(
//            str,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ str       :String,
//      capture     :inout Substring,
//      _ tail:     PatClosure = {true}
//   )->Bool
//   {
//      return
//         s(
//            str,
//            capture     :&capture,
//            tail
//         )
//   }
//  
//   @inline(__always) open func peek
//   (
//      _ str       :String,
//      capture     :inout Substring,
//      _ tail:     PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekStr(
//            str,
//            capture     :&capture,
//            tail
//         )
//   }
//
//   
//   // Match between n and m strings:
//   
//   @inline(__always) open func nTom
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomStr(
//         str,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peeknTom
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomStr(
//         str,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func nTom
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return nTomStr(
//         str,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomStr(
//         str,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   
//   // Optionally match a string:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   // Match zero or more strings:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//
//    
//   // Match one or more strings:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//  
//   @inline(__always) open func peekOneOrMore
//   (
//      _ str          :String,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreStr(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreStr(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//
//  
//   // Match single string, case insensitive:
//   
//   @inline(__always) open func onei
//   (
//      _ str       :String,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         si(
//            str,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeki
//   (
//      _ str       :String,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekStri(
//            str,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func onei
//   (
//      _ str       :String,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         si(
//            str,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekii
//   (
//      _ str       :String,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekStri(
//            str,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   // Match between n and m strings, case insensitive:
//   
//   
//   @inline(__always) open func nTomi
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomStri(
//            str,
//            howAggressive:howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeknTomi
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomStri(
//            str,
//            howAggressive:howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTomi
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomStri(
//            str,
//            capture     :&capture,
//            howAggressive:howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//  
//   @inline(__always) open func peeknTomi
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomStri(
//            str,
//            capture     :&capture,
//            howAggressive:howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Optionally match a string, case insensitive:
//   
//   @inline(__always) open func zeroOrOnei
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//  
//   @inline(__always) open func peekZeroOrOnei
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOnei
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOnei
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   // Match zero or more strings, case insensitive:
//   
//   @inline(__always) open func zeroOrMorei
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMorei
//   (
//      _ str          :String,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMorei
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrMorei
//   (
//      _ str          :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   // Match one or more strings, case insensitive:
//   
//   @inline(__always) open func oneOrMorei
//   (
//      _ str  :String,
//      howAggressive  :MatchType,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekOneOrMorei
//   (
//      _ str  :String,
//      howAggressive  :MatchType,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreStri(
//            str,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Consuming version:
//   
//   @inline(__always) open func oneOrMorei
//   (
//      _ str  :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   @inline(__always) open func peekOneOrMorei
//   (
//      _ str  :String,
//      capture        :inout Substring,
//      howAggressive  :MatchType,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreStri(
//            str,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   // Match single pattern:
//         
//   @inline(__always) open func one
//   (
//      block pat   :(PatClosure)->Bool,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         onePat(
//            block       :pat,
//            tail
//         )
//   }
//   
//   // Non-consuming version:
//   
//   @inline(__always) open func peek
//   (
//      block pat   :(PatClosure)->Bool,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOnePat(
//            block       :pat,
//            tail
//         )
//   }
//   
//   // Capturing/consuming version:
//   
//   @inline(__always) open func one
//   (
//      block pat   :(PatClosure)->Bool,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         onePat(
//            block       :pat,
//            capture     :&capture,
//            tail
//         )
//   }
//     
//   // Capturing/non-consuming version:
//   
//   @inline(__always) open func peek
//   (
//      block pat   :(PatClosure)->Bool,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOnePat(
//            block       :pat,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   // Match between n and m patterns:
//   
//   @inline(__always) open func nTom
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return nTomPat(
//         block          :block,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomPat(
//         block          :block,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return nTomPat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peeknTomPat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         n              :n,
//         m              :m,
//         tail
//      )
//   }
//   
//
//   
//   // Match zero or one patterns:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOnePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOnePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func zeroOrOne
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOnePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOnePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//       
//   // Match zero or more patterns
//   
//   @inline(__always) open func zeroOrMore
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrMorePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      block          :(PatClosure)->Bool,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrMorePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrMorePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrMorePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//  
//   
//   // Match one or more patterns:
//   
//   @inline(__always) open func oneOrMore
//   (
//      block          :(PatClosure)->Bool,
//     howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return oneOrMorePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      block          :(PatClosure)->Bool,
//     howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekOneOrMorePat(
//         block          :block,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return oneOrMorePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      block          :(PatClosure)->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekOneOrMorePat(
//         block          :block,
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//   
//
//   
//   // Match a single ASCII character from an ACSet:
//      
//   @inline(__always) open func one
//   (
//      _ cs        :ACSet,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneACSet(
//            cs,
//            tail
//         )
//   }
//    
//      
//   @inline(__always) open func peek
//   (
//      _ cs        :ACSet,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekACSet(
//            cs,
//            tail
//         )
//   }
//    
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ cs        :ACSet,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneACSet(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peek
//   (
//      _ cs        :ACSet,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekACSet(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   // Match between n and m ASCII characters from an ACSet:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :ACSet,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomACSet(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :ACSet,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomACSet(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomACSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomACSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//
//   
//   // Match zero or one ASCII characters
//   // from a charcter set:
//    
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs  :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneACSet(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs  :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneACSet(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs  :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneACSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs  :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneACSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//       
//   // Match zero or more characters from an ACSet:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ aCSet        :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreACSet(
//            aCSet,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ aCSet        :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreACSet(
//            aCSet,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ aCSet        :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreACSet(
//            aCSet,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ aCSet        :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreACSet(
//            aCSet,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//       
//   // Match one or more characters from an ACSet:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ aCSet        :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreACSet(
//            aCSet,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ aCSet        :ACSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreACSet(
//            aCSet,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ aCSet        :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreACSet(
//            aCSet,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ aCSet        :ACSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreACSet(
//            aCSet,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//  
//   // Match a single character from a CSet:
//      
//   @inline(__always) open func one
//   (
//      _ cs           :CSet,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneCSet(
//            cs,
//            tail
//         )
//   }
//   
//      
//   @inline(__always) open func peek
//   (
//      _ cs           :CSet,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekCSet(
//            cs,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneCSet(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peek
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekCSet(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//      
//
//   
//   // Match between n and m characters from a CSet:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :CSet,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomCSet(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :CSet,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomCSet(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomCSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomCSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//
//      
//   // Match zero or one characters
//   // from a charcter set:
//    
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs           :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneCSet(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs           :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneCSet(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneCSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs           :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneCSet(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//
//       
//   // Match zero or more characters from a CSet:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ cset         :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreCSet(
//            cset,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ cset         :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreCSet(
//            cset,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ cset         :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreCSet(
//            cset,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//       
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ cset         :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreCSet(
//            cset,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//       
//       
//   // Match one or more characters from a CSet:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ cset         :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//       return
//         oneOrMoreCSet(
//            cset,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ cset         :CSet,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//       return
//         peekOneOrMoreCSet(
//            cset,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ cset         :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//       return
//         oneOrMoreCSet(
//            cset,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ cset         :CSet,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//       return
//         peekOneOrMoreCSet(
//            cset,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//      
//
//   
//   // Match a single ASCII character from an SetC:
//      
//   @inline(__always) open func one
//   (
//      _ cs        :SetC,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneSetC(
//            cs,
//            tail
//         )
//   }
//   
//      
//   @inline(__always) open func peek
//   (
//      _ cs        :SetC,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekSetC(
//            cs,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ cs        :SetC,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneSetC(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peek
//   (
//      _ cs        :SetC,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekSetC(
//            cs,
//            capture     :&capture,
//            tail
//         )
//   }
//   
//   
//   // Match between n and m ASCII characters from an SetC:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomSetC(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomSetC(
//            cs,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//
//   
//   // Match zero or one characters
//   // from a character set:
//    
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//    
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrOneSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrOneSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//    
//       
//   // Match zero or more characters from an SetC:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//    
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//       
//   // Match one or more characters from a SetC:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ cs           :SetC,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreSetC(
//            cs,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ cs           :SetC,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreSetC(
//            cs,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//
//   // Match a single whitespace character:
//            
//   @inline(__always) open func one
//   (
//      _ wst       :WhitespaceType,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         ws( tail )
//   }
//            
//   @inline(__always) open func peek
//   (
//      _ wst       :WhitespaceType,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekWS( tail )
//   }
//         
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ wst       :WhitespaceType,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         ws(
//            capture     :&capture,
//            tail
//         )
//   }
//         
//   
//   @inline(__always) open func peek
//   (
//      _ wst       :WhitespaceType,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekWS(
//            capture     :&capture,
//            tail
//         )
//   }
//         
//   // Match zero or one whitespace characters
//    
//
//   @inline(__always) open func zeroOrOne
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOneWS(
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//    
//
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOneWS(
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//    
//   // Capturing version:
//   
//   @inline(__always) open func zeroOrOne
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return zeroOrOneWS(
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//    
//   
//   @inline(__always) open func peekZeroOrOne
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return peekZeroOrOneWS(
//         capture        :&capture,
//         howAggressive  :howAggressive,
//         tail
//      )
//   }
//    
//   // Match between n and m whitespace characters:
//   
//   @inline(__always) open func nTom
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomWS(
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomWS(
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTomWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peeknTom
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail:PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTomWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n:n,
//            m:m,
//            tail
//         )
//   }
//         
//   // Match zero or more whitespace characters
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreWS(
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreWS(
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   // Capture version:
//   
//   @inline(__always) open func zeroOrMore
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         zeroOrMoreWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekZeroOrMore
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekZeroOrMoreWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//
//          
//   // Match one or more whitespace characters
//      
//   @inline(__always) open func oneOrMore
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreWS(
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//      
//   @inline(__always) open func peekOneOrMore
//   (
//      _ wst          :WhitespaceType,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreWS(
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//   // Capturing version:
//   
//   @inline(__always) open func oneOrMore
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         oneOrMoreWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//   
//   @inline(__always) open func peekOneOrMore
//   (
//      _ wst          :WhitespaceType,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peekOneOrMoreWS(
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            tail
//         )
//   }
//
//
//  
//   
//   // Match an integer string character:
//      
//   @inline(__always) open func one
//   (
//      _ anInt     :IntPatType,
//      _ intRtnVal :inout Int,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return integer( &intRtnVal, tail )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ anInt     :IntPatType,
//      _ intRtnVal :inout Int,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return integer( &intRtnVal, capture:&capture, tail )
//   }
//   
//   // Match a floating-point string character:
//      
//   @inline(__always) open func one
//   (
//      _ aFloat    :FloatPatType,
//      _ fltRtnVal :inout Double,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return floatingPoint( &fltRtnVal, tail )
//   }
//   
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ aFloat    :FloatPatType,
//      _ fltRtnVal :inout Double,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return floatingPoint( &fltRtnVal, capture:&capture, tail )
//   }
//   
//   // Match a C-Style identifier character:
//      
//   @inline(__always) open func one
//   (
//      _ anID      :IDType,
//      _ theID     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      return identifier( &theID, tail )
//   }
//   
//   
//   // Handle user-defined matches:
//      
//   @inline(__always) open func one
//   (
//      _ cmp       :( _ ch:Character )->Bool,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart  = cursor
//      let saveEnd    = endStr
//      var result     = false
//
//      if cursor < endStr && cmp( haystack[ cursor ] )
//      {
//         incCursor()
//         result = tailGate( tail )
//      } // endif if let range...
//
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end one
//    
//   // Capturing version:
//   
//   @inline(__always) open func one
//   (
//      _ cmp       :( _ ch:Character )->Bool,
//      capture     :inout Substring,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart  = cursor
//      let saveEnd    = endStr
//      var result     = false
//
//      if cursor < endStr && cmp( haystack[ cursor ] )
//      {
//         incCursor()
//         result = tailGate( tail )
//         if result
//         {
//            capture = haystack[ saveStart..<haystack.index(after:saveStart) ]
//         }
//            
//      } // endif if let range...
//
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end one
//
//
//
//   // nTom special matching function:
//   
//   @inline(__always) open func nTom
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let saveEnd          = endStr
//      var patCnt     :Int  = 0
//      var fence      :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n strings (done for both
//      // eager and lazy matching):
//
//      if n > 0
//      {
//         repeat
//         {
//            result = cursor < endStr && cmp( haystack[ cursor ] )
//            if result
//            {
//               incCursor()
//               patCnt = patCnt + 1
//            }
//          } while result && patCnt < n
//      } // endif n>0
//      
//      // If we fail to match at least n copies of the string,
//      // then return failure:
//      
//      if !result
//      {
//         return restoreIndexes(
//            result,
//            saveStart,
//            saveEnd
//         )
//      }
//
//      // fence specifies the number of strings
//      // that must remain when backtracking occurs:
//      
//      fence = patCnt
//      
//      // Handle eager matching here.
//      // Treat lazy/not consuming like eager.
//      
//      if howAggressive == .eager
//      {
//         // If we matched at least n strings, see
//         // if we can match up to m additional strings:
//         
//         if result
//         {
//            if n < m    // n==m is a special case, handled above
//            {
//              repeat
//               {
//                  result = cursor < endStr && cmp( haystack[ cursor ] )
//                  if result   // True if matched.
//                  {
//                     incCursor()
//                     patCnt = patCnt + 1
//                  }
//               } while result && patCnt < m
//               result = true // Because we've match at least n so far.
//            } // endif n<m
//                       
//            // If we are not consuming, backtracking doesn't
//            // make sense. Just accept match of up to m strings:
//            
//            if result
//            {
//               // If we've matched at least n strings, things
//               // are looking good so far...
//               
//              repeat
//               {
//                  // Match the pattern following nTomStr;
//                  // If it fails, we made need to backtrack
//                  // to as few as n matched strings:
//                  
//                  result = tailGate( tail )
//                  if !result
//                  {
//                     // backtracking has to occur:
//                     
//                     patCnt -= 1
//                     if patCnt >= fence
//                     {
//                        decCursor()
//                     } // endif
//                  } // endif !result
//               } while !result && patCnt >= fence
//               
//            } // endif result
//         } // endif result
//         result = result && patCnt >= fence && !failFence
//      }
//      else // lazy/reluctant matching
//      {
//         repeat
//         {
//            // Match the pattern following nTomStr;
//            // If it fails, we need to try matching
//            // another string using nTomStr:
//
//            result = tailGate( tail )
//            if result
//            {
//               break
//            }
//           
//            // If the closure failed and has backtracked
//            // here, see if we can consume another string:
//            
//            if patCnt <= m
//            {
//               // Code can match up to m strings.
//               
//               result = cursor < endStr && cmp( haystack[ cursor ] )
//               if result   // True if matched.
//               {
//                  incCursor()
//                  patCnt = patCnt + 1
//               }
//            } // endif strCnt
//         } while result && patCnt <= m
//          result = result && patCnt <= m
//      } // endif howAggressive
//      
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end nTom
//
//   // Note: Because the following doesn't capture data,
//   // howAggressive is always .eager:
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let saveEnd          = endStr
//      var patCnt     :Int  = 0
//      var fence      :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n strings (done for both
//      // eager and lazy matching):
//
//      if n > 0
//      {
//         repeat
//         {
//            result = cursor < endStr && cmp( haystack[ cursor ] )
//            if result
//            {
//               incCursor()
//               patCnt = patCnt + 1
//            }
//          } while result && patCnt < n
//      } // endif n>0
//      
//      // If we fail to match at least n copies of the string,
//      // then return failure:
//      
//      if !result
//      {
//         return restoreIndexes(
//            result,
//            saveStart,
//            saveEnd
//         )
//      }
//
//      // fence specifies the number of strings
//      // that must remain when backtracking occurs:
//      
//      fence = patCnt
//      
//      // Because we are not consuming,
//      // treat lazy/not consuming like eager.
//      
//      // If we matched at least n strings, see
//      // if we can match up to m additional strings:
//      
//      if result
//      {
//         if n < m    // n==m is a special case, handled above
//         {
//           repeat
//            {
//               result = cursor < endStr && cmp( haystack[ cursor ] )
//               if result   // True if matched.
//               {
//                  incCursor()
//                  patCnt = patCnt + 1
//               }
//            } while result && patCnt < m
//            result = true // Because we've match at least n so far.
//         } // endif n<m
//                    
//         // If we are not consuming, backtracking doesn't
//         // make sense. Just accept match of up to m strings:
//         
//         if result
//         {
//            cursor = saveStart
//            result = tailGate( tail )
//         } // endif result
//      } // endif result
//      result = result && patCnt >= fence && !failFence
//
//      
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end nTom
//
//   // Capturing version:
//   
//   @inline(__always) open func nTom
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType = .eager,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let captureStart     = cursor
//      let saveEnd          = endStr
//      var captureEnd       = endStr
//      var patCnt     :Int  = 0
//      var fence      :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n strings (done for both
//      // eager and lazy matching):
//
//      if n > 0
//      {
//         repeat
//         {
//            result = cursor < endStr && cmp( haystack[ cursor ] )
//            if result
//            {
//               incCursor()
//               patCnt = patCnt + 1
//            }
//          } while result && patCnt < n
//      } // endif n>0
//      
//      // If we fail to match at least n copies of the string,
//      // then return failure:
//      
//      if !result
//      {
//         return restoreIndexes(
//            result,
//            saveStart,
//            saveEnd
//         )
//      }
//
//      // fence specifies the number of strings
//      // that must remain when backtracking occurs:
//      
//      fence = patCnt
//      
//      // Handle eager matching here.
//      // Treat lazy/not consuming like eager.
//      
//      if howAggressive == .eager
//      {
//         // If we matched at least n strings, see
//         // if we can match up to m additional strings:
//         
//         if result
//         {
//            if n < m    // n==m is a special case, handled above
//            {
//              repeat
//               {
//                  result = cursor < endStr && cmp( haystack[ cursor ] )
//                  if result   // True if matched.
//                  {
//                     incCursor()
//                     patCnt = patCnt + 1
//                  }
//               } while result && patCnt < m
//               result = true // Because we've match at least n so far.
//            } // endif n<m
//                       
//            // If we are not consuming, backtracking doesn't
//            // make sense. Just accept match of up to m strings:
//            
//            if result
//            {
//               // If we've matched at least n strings, things
//               // are looking good so far...
//               
//              repeat
//               {
//                  // Match the pattern following nTomStr;
//                  // If it fails, we made need to backtrack
//                  // to as few as n matched strings:
//                  
//                  captureEnd = cursor
//                  result = tailGate( tail )
//                  if !result
//                  {
//                     // backtracking has to occur:
//                     
//                     patCnt -= 1
//                     if patCnt >= fence
//                     {
//                        decCursor()
//                        captureEnd = cursor
//                     } // endif
//                  } // endif !result
//               } while !result && patCnt >= fence
//               
//            } // endif result
//         } // endif result
//         result = result && patCnt >= fence && !failFence
//      }
//      else // lazy/reluctant matching
//      {
//         repeat
//         {
//            captureEnd = cursor
//            
//            // Match the pattern following nTomStr;
//            // If it fails, we need to try matching
//            // another string using nTomStr:
//
//            result = tailGate( tail )
//            if result
//            {
//               break
//            }
//           
//            // If the closure failed and has backtracked
//            // here, see if we can consume another string:
//            
//            if patCnt <= m
//            {
//               // Code can match up to m strings.
//               
//               result = cursor < endStr && cmp( haystack[ cursor ] )
//               if result   // True if matched.
//               {
//                  incCursor()
//                  patCnt = patCnt + 1
//               }
//            } // endif strCnt
//         } while result && patCnt <= m
//          result = result && patCnt <= m
//      } // endif howAggressive
//      
//      // Capturing, so extract text from captureStart to captureEnd:
//
//      if result
//      {
//         capture = haystack[ captureStart..<captureEnd ]
//      } // endif cap
//
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end nTom
//
//   
//   // Because the following function is non-consuming,
//   // .eager is also assumed.
//   
//   @inline(__always) open func peeknTom
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let captureStart     = cursor
//      let saveEnd          = endStr
//      var captureEnd       = endStr
//      var patCnt     :Int  = 0
//      var fence      :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n strings (done for both
//      // eager and lazy matching):
//
//      if n > 0
//      {
//         repeat
//         {
//            result = cursor < endStr && cmp( haystack[ cursor ] )
//            if result
//            {
//               incCursor()
//               patCnt = patCnt + 1
//            }
//          } while result && patCnt < n
//      } // endif n>0
//      
//      // If we fail to match at least n copies of the string,
//      // then return failure:
//      
//      if !result
//      {
//         return restoreIndexes(
//            result,
//            saveStart,
//            saveEnd
//         )
//      }
//
//      // fence specifies the number of strings
//      // that must remain when backtracking occurs:
//      
//      fence = patCnt
//      
//      // Handle eager matching here.
//      // Treat lazy/not consuming like eager.
//      
//         // If we matched at least n strings, see
//         // if we can match up to m additional strings:
//         
//         if result
//         {
//            if n < m    // n==m is a special case, handled above
//            {
//              repeat
//               {
//                  result = cursor < endStr && cmp( haystack[ cursor ] )
//                  if result   // True if matched.
//                  {
//                     incCursor()
//                     patCnt = patCnt + 1
//                  }
//               } while result && patCnt < m
//               result = true // Because we've match at least n so far.
//            } // endif n<m
//                       
//            // If we are not consuming, backtracking doesn't
//            // make sense. Just accept match of up to m strings:
//            
//            if result
//            {
//               captureEnd = cursor
//               cursor = saveStart
//               result = tailGate( tail )
//            } // endif result
//         } // endif result
//         result = result && patCnt >= fence && !failFence
//      
//      // Capturing, so extract text from captureStart to captureEnd:
//
//      if result
//      {
//         capture = haystack[ captureStart..<captureEnd ]
//      } // endif cap
//
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end nTom
//
//   
//   // Match zero or one special functions:
//   
//   open func zeroOrOne
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            howAggressive  :howAggressive,
//            n              :0,
//            m              :1,
//            tail
//       )
//   } // end zeroOrOne
//
//   
//   open func peekZeroOrOne
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            n              :0,
//            m              :1,
//            tail
//       )
//   } // end zeroOrOne
//
//   // Capturing version:
//   
//   open func zeroOrOne
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            capture        :&capture,
//             howAggressive  :howAggressive,
//            n              :0,
//            m              :1,
//            tail
//       )
//   } // end zeroOrOne
//
//   
//   open func peekZeroOrOne
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            capture        :&capture,
//            n              :0,
//            m              :1,
//            tail
//       )
//   } // end zeroOrOne
//
//   
//   // Match zero or more special functions:
//   
//   open func zeroOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            howAggressive  :howAggressive,
//            n              :0,
//            m              :Int.max,
//            tail
//       )
//   } // end zeroOrMore
//
//   
//   open func peekZeroOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            n              :0,
//            m              :Int.max,
//            tail
//       )
//   } // end peekZeroOrMore
//
//   // Capturing version:
//   
//   open func zeroOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n              :0,
//            m              :Int.max,
//            tail
//       )
//   } // end zeroOrMore
//
//   
//   
//   open func peekZeroOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            capture        :&capture,
//            n              :0,
//            m              :Int.max,
//            tail
//       )
//   } // end peekZeroOrMore
//
//   
//   // Match one or more special functions:
//   
//   open func oneOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            howAggressive  :howAggressive,
//            n              :1,
//            m              :Int.max,
//            tail
//       )
//   } // end zeroOrMore
//
//   
//   open func peekOneOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            n              :1,
//            m              :Int.max,
//            tail
//       )
//   } // end zeroOrMore
//
//   // Capturing version:
//   
//   open func oneOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      howAggressive  :MatchType  = .eager,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         nTom(
//            cmp,
//            capture        :&capture,
//            howAggressive  :howAggressive,
//            n              :1,
//            m              :Int.max,
//            tail
//       )
//   } // end oneOrMore
//   
//   open func peekOneOrMore
//   (
//      _ cmp          :( _ ch:Character )->Bool,
//      capture        :inout Substring,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      return
//         peeknTom(
//            cmp,
//            capture        :&capture,
//            n              :1,
//            m              :Int.max,
//            tail
//       )
//   } // end peekOneOrMore


} // extension Pattern

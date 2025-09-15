import Foundation




//----------------------------------------------------------
// Various types the Pattern class uses:

// Trailing closure type for most pattern
// matching functions:

public typealias PatClosure    = ()->Bool
public typealias PatClosure2   = (PatClosure)->Bool
public typealias ChoiceClosure = (PatClosure)->Bool

// Special type for the choiceOf matching
// function (it expects an array of closures
// as an argument).

public typealias ChoiceType = [ChoiceClosure]


// These are needed to pass parameters by
// reference and avoiding overlapping access errors.

public class RefDouble
{
   public var d :Double
   
   public init()
   {
      d = 0.0
   }
   
   public init( _ d:Double )
   {
      self.d = d
   }
}

public class RefInt
{
   public var i :Int
   
   public init()
   {
      i = 0
   }
   
   public init( _ i:Int )
   {
      self.i = i
   }

}


public class RefSubstringIndex
{
   public var ndx :Substring.Index
   
   public init( _ s:Substring )
   {
      ndx = s.startIndex
   }
}

public class RefSubstring
{
   public var s :Substring
   
   public init( _ s:Substring )
   {
      self.s = s
   }
   public init()
   {
      self.s = ""
   }
}



//--------------------------------------------
// Pattern class
//
// Generic pattern matching class.
// Matching functions handle regular languages
// (regular expressions) as well as a fair
// number of context-free languages (context-
// free grammars). In particular, this will
// handle most non-left-recursive LL(1)
// languages.



open class Pattern
{
   // Here are the main properties for Pattern.
   // 1. haystack is the string that the matching
   //    functions will test against. The haystack
   //    property should be treated as an immutable
   //    value during string matching (obviously it
   //    must change at the beginning of a match
   //    when the caller passes along the string
   //    to match against, but the string must not
   //    change from that point forward.
   //
   // 2. cursor is a "cursor" into haystack.
   //    It advances through the string as the
   //    matching functions match characters in
   //    the string. Note that cursor is
   //    independent of haystack.cursor,
   //    which never changes.
   //
   // 3. endStr is the index just beyond the
   //    last character the matching functions
   //    will test against. This is never greater
   //    than haystack.endStr, but it could be
   //    less than haystack.endStr when back-
   //    tracking occurs.
   //
   // 4. failFence is a varable that, once set
   //    true, will cause all successive match
   //    functions to fail.
   
   public     var haystack   :String
   public     var startStr   :String.Index
   public     var cursor     :String.Index
   public     var endStr     :String.Index
   public     var failFence  :Bool


  
 
   // Generic initializer for a Pattern object.
   // Sets up the general properties so that
   // any attempt to call a matching function
   // before explicitly calling "match()" won't
   // crash the system.
   
   /**
   Pattern..init(  ) --
   Creates a  Pattern object with safe initial values.
   
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  somePatVar = Pattern( ).
   */

   public init()
   {
      // Bogus values just to keep the
      // compiler happy and prevent problems
      // in the event the caller doesn't call
      // match before anything else:
      
      haystack       = ""
      startStr       = haystack.startIndex
      cursor         = haystack.startIndex
      endStr         = haystack.endIndex
      
      // Initialize failFence false
      // so that we don't automatically fail:
      
      failFence      = false
   }

   // Functions that manipulate string indexes
   // (in particular, the cursor property)
   // Stuck here (rather than embedded in the
   // string matching functions) because closure
   // capturing sometimes messes with these values,
   // so they were moved out of all closures in
   // this code.
   
   
   @inlinable
   @inline(__always)
   public final func decCursor()
   {
      cursor = haystack.index(before: cursor)
   }
   
   // This one increments the cursor by
   // one character position.
   
   @inlinable @inline(__always)
   public final func incCursor()
   {
      haystack.formIndex(after: &cursor)
   }
   
   // This once conditionally increments cursor:
   
   @inlinable
   @inline(__always)
   public final func incCursor( _ doInc: Bool )
   {
      if doInc
      {
         haystack.formIndex(after: &cursor)
      }
   }
   
   // This one increments the index supplied as an argument
   // and then assigns that to cursor:
   
   @inlinable
   @inline(__always)
   public final func incCursor( from index: String.Index )
   {
      cursor = haystack.index(after: index)
   }
   
   // This function bumps cursor by the number of
   // characters passed as an argument:
   
   @inlinable
   @inline(__always)
   public final func addCursor( _ offset: Int )
   {
      haystack.formIndex( &cursor, offsetBy: offset )
   }

   // Most pattern matching functions preserve the
   // cursor and endStr cursors (string indexes).
   // This inline function conditionally restores
   // the save values if the match failed. (If the
   // match succeeds, the matching functions leave
   // cursor and endStr at the position after
   // the match.)
   
   @inline(__always) public final func restoreIndexes
   (
      _ result    :Bool,
      _ saveStart :String.Index,
      _ saveEnd   :String.Index
   )->Bool
   {
      if !result
      {
      
       // Must restore saved values on failure:
       
         cursor  = saveStart
         endStr    = saveEnd
      }
      return result
   }
   
   // tailGate(tail)-
   //
   // This function checks to see if failFence is
   // true before and after calling tail. If so,
   // it returns failure (false). Otherwise, it
   // returns tail's return value:
   
   @inline(__always) public final func tailGate( _ tail:()->Bool = {true} )->Bool
   {
      // Note: the unusual expression:
      // tailGate( tail )
      // exists because tail() could modify
      // failFence as a side effect. However,
      // we don't want to call tail if
      // failFence is false to begin with,
      // so the check occurs before and after
      // the call to tail.

      return !failFence && tail() && !failFence
   }
   

   
   //-------------------------------------------------
   //
   // match-
   //
   // This is the first function in a pattern matching
   // sequence. It *must* be the first function called
   // as it sets up all the class-global values.
   //
   // A typical pattern matching sequence looks like this:
   //
   // var p = Pattern()
   //
   // p.match( theStringToUse )
   // {
   //    pattern matching functions
   // }
   //
   // Note that the matching functions appear in the
   // trailing closure. Almost all matching functions
   // have trailing closures, so a complete pattern
   // match might look something like:
   //
   // p.match( theStringToUse )
   // {
   //    patFunc1()
   //    {
   //       patFunc2()
   //       {
   //          patFunc3()
   //          {
   //             patFunc4()
   //             {
   //                ...
   //             }
   //          }
   //       }
   //    }
   // }
   //
   // To avoid the "flying wedge" pattern, the
   // convention is to not indent the closures
   // and put the publicing brace after the
   // matching function (except for the
   // original call to "match") for longer
   // matching sequences:
   //
   // p.match( theStringToUse )
   // {
   //    patFunc1(){
   //    patFunc2(){
   //    patFunc3(){
   //    patFunc4(){
   //       ...
   //    // Stack up all the closing braces here
   //    // except for p.match's corresponding
   //    // brace:
   
   //    }}}}
   // }
   //
   // Fortunately XCode's brace-matching function
   // helps you figure out exactly how many braces
   // to attach to the end of the pattern matching
   // closures.
   //
   // If you're wondering why the pattern matching
   // code nests the trailing closures this way,
   // the reason is simple-it allows for easy
   // backtracking.
   //
   // In theory, you could pass the name of a function
   // as the tail closure (rather than using a trailing
   // closure), for example:
   //
   // func closureFunction( _ tail:PatClosure )->Bool
   // {
   //     body with matching code.
   // }
   //
   // p.match( someString, closureFunction )
   //
   // This might be useful, for example, if you have
   // a small library of patterns you want to use
   // in various places in your program.
   //
   // Note that the tail closure (either a trailing
   // closure or a function passed to match) must
   // return a Bool value. If true, the match
   // succeeds; if false, the match fails.
   
   /**
   match( \_:PatClosure)->Bool --
   Matches supplied string against trailing pattern matching functions
   
   - parameter toMatch:String to match
   - parameter tail: Trailing closure with additional pattern matching functions.
   - returns: Bool
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on following pattern matching functions
         Average case is probably between O(n+m) and O((n+m))^2) where n is the
         length of the start parameter and m is the number of trailing pattern matching
         functions.
   - Usage:  boolResult = patVar.match( s ){ additional pattern matching functions }
   */

   public final func match( _ toMatch:String, _ tail:PatClosure = {true} )->Bool
   {
      // Match code starts here:
      
      haystack  = toMatch
      cursor      = toMatch.startIndex
      endStr      = toMatch.endIndex
      
      // Kick off the pattern matching by executing
      // the closure (tail) following the call
      // to match.

      return tailGate( tail )
   } // end match
   
   /**
   match( \_:start:end:PatClosure)->Bool --
   Matches supplied string against trailing pattern matching functions
   
   - parameter theStr:String to match
   - parameter start:Starting index into s where the pattern matching begins.
   - parameter end:Ending index into s where the matching stops.
   - parameter tail:Trailing closure with additional pattern matching functions.
   - returns: Bool
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on following pattern matching functions
         Average case is probably between O(n+m) and O((n+m))^2) where n is the
         length of the start parameter and m is the number of trailing pattern matching
         functions.
   - Usage:  boolResult = patVar.match( s, start:startingIndex, end:endingIndex ){ additional pattern matching functions }
   - Note: This is a special version of match that allows the caller to specify the starting and ending
         indices within a string (rather than the whole string). This is mainly used within an existing
         pattern matching sequence rather than to start off a new pattern match. However,
         you could use it to match a portion (substring) of some string.
   */
   
   public final func match(
      _ theStr :String,
        start  :String.Index,
        end    :String.Index,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      
      // Make sure the indices passed in
      // are reasonable (both must appear
      // within the same string):
      
      precondition(
            start >= theStr.startIndex
         && start <  theStr.endIndex
         && end   >= theStr.startIndex
         && end   <=  theStr.endIndex,
         "match: Illegal start/end values"
      )
      let   savehaystack   = haystack
      let   saveCursor     = cursor
      let   saveStart      = startStr
      let   saveEndStr     = endStr
      let   saveFailFence  = failFence

      haystack    = theStr
      startStr    = start
      cursor      = start
      endStr      = end

      let result = tailGate( tail )
      
      haystack    = savehaystack
      cursor      = saveCursor
      startStr    = saveStart
      endStr      = saveEndStr
      failFence   = saveFailFence
      
      return restoreIndexes(
         result,
         saveCursor,
         saveEndStr
      )
   } // end match
   
   
   public final func match(
      _ theStr :String,
        start  :String.Index,
        end    :String.Index,
        pat    :PatClosure,
      _ tail   :PatClosure
   )->Bool
   {
      
      // Make sure the indices passed in
      // are reasonable (both must appear
      // within the same string):
      
      precondition(
            start >= theStr.startIndex
         && start <  theStr.endIndex
         && end   >= theStr.startIndex
         && end   <=  theStr.endIndex,
         "match: Illegal start/end values"
      )
      let   savehaystack   = haystack
      let   saveStart      = startStr
      let   saveCursor     = cursor
      let   saveEndStr     = endStr
      let   saveFailFence  = failFence

      haystack    = theStr
      cursor      = start
      startStr    = start
      endStr      = end

      var result = tailGate( pat )
      
      haystack    = savehaystack
      startStr    = saveStart
      cursor      = saveCursor
      endStr      = saveEndStr
      failFence   = saveFailFence
      
      result = result && tailGate( tail )
      return restoreIndexes(
         result,
         saveCursor,
         saveEndStr
      )
   } // end match
   


   //---------------------------------------------------
   // Various utility/cursor-related routines.
   //
   // Pattern.succeed always succeeds:
   
   /**
   succeed()->Bool --
   Pattern matching function that always succeeds (and doesn't consume any characters).
   
   - returns: Bool (always true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  succeed( )
   - Note: This is one of the few pattern matching functions that does not allow a
         trailing closure (which wouldn't make sense). Typically, you use this function
         when you've reached the end of the matching operation. Note that succeed()
         is equivalent to the trailing closure "{true}". Use of this is optional, as most
         pattern matching functions have a default trailing closure of {true}.
   */
   
   public final func succeed()->Bool
   {
      return true
   } // end succeed

   /**
   fail()->Bool --
   Pattern matching function that always fails.
   
   - returns: Bool (always false)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  fail( )
   - Note: This is one of the few pattern matching functions that does not allow a
         trailing closure (which wouldn't make sense). Typically, you use this function
         when you've reached some dead end in the matching operation and you
         want to force a failure. This can invoke backtracking in earlier matching
         functions, so success could still occur if a different alternate occurs
         during backtracking. This is equivalent to the trailing closure {false}.
   */

   public final func fail()->Bool
   {
      return false
   } // end fail
   
   /**
   fence()->Bool --
   Pattern matching function that always fails, and disallows backtracking.
   
   - returns: Bool (always false)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  fence( )
   - Note: This is one of the few pattern matching functions that does not allow a
         trailing closure (which wouldn't make sense). Typically, you use this function
         when you've reached some dead end in the matching operation and you
         want to force a total failure. This diffes from fail() insofar as it forces a
         complete failure of the matching, disallowing backtracking from returning
         true along some other path.
   */
   
   public final func fence( _ tail:PatClosure = {false} )->Bool
   {
      failFence = true
      failFence = !tail() || failFence
      return failFence
   } // end fence
   
   /**
   markPos(mark:\_:)->Bool --
   Marks the current "cursor" position in the string during matching.
   
   - parameter mark:String.Index; Call returns the cusor position in mark.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure to continue the pattern matching.
   - returns: Bool (result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  mark( markVar ){ additional pattern matching functions }
   - Note: Use this with the capture function to extract a portion of the matched string.
         Typical markPos and capture usage:
````
         var theMark:String.Index
         var theStr:String
         .
         .
         .
         markPos( theMark ){
            more pattern matching code 1
         capture( theStr, theMark ){
            more pattern matching code 2
         }...}
````
         
      theStr.s will contain all the text in "more pattern matching code 1".
      Note that markPos and capture do their work even if the code after
      fails. Worse yet, if backtracking occurs across a markPos/capture pair,
      the code will make copies of the string multiple times (dragging
      down performance). So be careful how you use these functions.
      The best place for a capture is in the last trailing closure in a
      match sequence. That way, the copy only happens once.
      Note: to access the string, use "theStr.s", the tag field will be ".str".
   */
   
   public final func markPos
   (
      mark  :RefSubstringIndex,
      _ tail:PatClosure = {true}
   )->Bool
   {
      mark.ndx = cursor
      return tail()
   }
   
   /**
   capture( dest:mark:\_:)->Bool --
   Extracts the string from the last mark (that stored a cursor position in theMark)
   position to (but not including) the current cursor position.
   
   - parameter dest:String; capture stores the Substring into dest
   - parameter mark:String.Index; Value containing a string index saved from a call to markPos.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(n) in the length of the extracted string.
   - Usage:  capture( destRefVal, markRefVal ){ additional pattern matching functions }
   - Note: Use this with the markPos function to extract a portion of the matched string.
         Typical markPos and capture usage:
````
         var theMark:String.Index
         var theStr:String
         .
         .
         .
         markPos( theMark ){
            more pattern matching code 1
         capture( theStr, theMark ){
            more pattern matching code 2
         }...}
````
         
      theStr.s will contain all the text in "more pattern matching code 1".
      Note that markPos and capture do their work even if the code after
      fails. Worse yet, if backtracking occurs across a markPos/capture pair,
      the code will make copies of the string multiple times (dragging
      down performance). So be careful how you use these functions.
      The best place for a capture is in the last trailing closure in a
      match sequence. That way, the copy only happens once.
      Note: to access the string, use "theStr.s", the tag field will be ".str".
   */

   
   public final func capture
   (
      dest  :RefSubstring,
      mark  :String.Index,
      _ tail:PatClosure = {true}
   )->Bool
   {
      dest.s = haystack[ mark..<cursor ]
      return tail()
   }
   
   /**
   eos(\_: )->Bool --
   Matches the end of the string.
   
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if not at eos, else result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  eos( ){ additional pattern matching functions }
   - Note: eos requires a trailing closure. This may seem strange as there's nothing
         left to match, but a call to the position could back things up.
   */
   
   public final func eos( _ tail:PatClosure = {true} )->Bool
   {
      if cursor == endStr
      {
         return tailGate( tail )
      }
      return false
   } // end eos
   
   /**
   eol(\_: )->Bool --
   Matches the end of a line.
   
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if not at eos, else result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  eos( ){ additional pattern matching functions }
   - Note: eos requires a trailing closure. This may seem strange as there's nothing
         left to match, but a call to the position could back things up.
   */
   
   public final func eol( _ tail:PatClosure = {true} )->Bool
   {
      if cursor >= endStr || haystack[ cursor ] == "\n"
      {
         return tailGate( tail )
      }
      return false
   } // end eol
   
   /**
   bos(\_: )->Bool --
   Matches the beginning of the string.
   
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if not at beginning of string, result from trailing closure if at BOS)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  bos( ){ additional pattern matching functions }
   */
   
   public final func bos( _ tail:PatClosure = {true} )->Bool
   {
      if cursor == startStr
      {
         return tailGate( tail )
      }
      return false
   } // end bos
   
   /**
   bol(\_: )->Bool --
   Matches the beginning of a line.
   
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if not at beginning of string, result from trailing closure if at BOS)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  bol( ){ additional pattern matching functions }
   */
   
   public final func bol( _ tail:PatClosure = {true} )->Bool
   {
      if cursor == startStr || haystack[ haystack.index( before:cursor ) ] == "\n"
      {
         return tailGate( tail )
      }
      return false
   } // end bos
   
   /**
   atPos( \_: \_: )->Bool --
   Returns true if the current "cursor" position is at the nth character in the string.
   
   - parameter n:Int; Character position to test.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if not at specified position, else result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(n) based on the length of the matching string.
   - Usage:  atPos( n  ){ additional pattern matching functions }
   */
   
   public final func atPos( _ n:Int, _ tail:PatClosure = {true} )->Bool
   {
      var result = false
      let nIndex = haystack.index( haystack.startIndex, offsetBy: n )
      if cursor == nIndex
      {
         let saveStart  = cursor
         let saveEnd    = endStr
         
         result         = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return false
   }
   
   /**
   position( \_: \_: )->Bool --
   Repositions the cursor to the nth character in the string.
   
   - parameter n:Int; Character position.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if n is out of range, else result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(n) based on the length of the matching string.
   - Usage:  position( n  ){ additional pattern matching functions }
   */
   
   public final func position
   (
      _ n      :Int,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result = false
      let nIndex =
         haystack.index(
            haystack.startIndex,
            offsetBy: n,
            limitedBy: endStr
         )
      if var nIndex
      {
         let saveStart  = cursor
         let saveEnd    = endStr
         
         // Just to be safe:
         
         if nIndex < haystack.startIndex
         {
            nIndex = haystack.startIndex
         }
         cursor     = nIndex
         result     = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return result
   }
   
   // Capturing version:
   
   public final func position
   (
      _ n      :Int,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result = false
      let nIndex =
         haystack.index(
            haystack.startIndex,
            offsetBy: n,
            limitedBy: endStr
         )
      if var nIndex
      {
         let saveStart  = cursor
         let saveEnd    = endStr
         
         // Just to be safe:
         
         if nIndex < haystack.startIndex
         {
            nIndex = haystack.startIndex
         }
         if nIndex < cursor // Positioned backwards
         {
            capture.s = haystack[ nIndex..<cursor ]
         }
         else // Position moved forward:
         {
            capture.s = haystack[ cursor..<nIndex ]
         }
       
         cursor     = nIndex
         result     = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return result
   }
      
   /**
   skip( \_: \_: )->Bool --
   Skips over n characters in the string.
   
   - parameter n:Int; Number of characters to skip.
   - parameter capture:Ref; Placed skipped characters here. (Capture version only.)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (false if n is out of range, else result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(n).
   - Usage:  skip( n  ){ additional pattern matching functions }
   - note:n may be negative, in which case this function backs up characters.
   */
    
   public final func skip
   (
      _ n      :Int,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result     = false
      let saveStart  = cursor
      let saveEnd    = endStr
      
      let nIndex =
         haystack.index(
            cursor,
            offsetBy: n
         )
      
      // Make sure new index is in range:
      
      if (nIndex >= haystack.startIndex && nIndex <= haystack.endIndex)
      {
         cursor     = nIndex
         result     = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return result
   }
   
   // Capturing version:
   
   public final func skip
   (
      _ n      :Int,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result     = false
      let saveStart  = cursor
      let saveEnd    = endStr
      
      let nIndex =
         haystack.index(
            cursor,
            offsetBy: n
         )
      
      // Make sure new index is in range:
      
      if (nIndex >= haystack.startIndex && nIndex <= haystack.endIndex)
      {
         if nIndex < saveStart   // Skipped backward
         {
            capture.s  = haystack[nIndex..<saveStart ]
         }
         else // Skipped forward:
         {
            capture.s  = haystack[saveStart..<nIndex ]
         }
         cursor      = nIndex
         result      = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return result
   }
   
   /**
   getPos( \_: \_: )->Bool --
   Returns 0-based character position of the cursor in the string.
   
   - parameter curPos:Int; getPos places current 0-based position in curPos.i.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from trailing closure)
   - Author: Randall Hyde
   - Complexity: O(n), based on the length of the match string.
   - Usage:  getPos( curPos  ){ additional pattern matching functions }
   */
   
   public final func getPos( _ curPos:RefInt, _ tail:PatClosure = {true} )->Bool
   {
       curPos.i =
         haystack.distance(
            from: haystack.startIndex,
            to: cursor
         )
      return tail()
   }
   
   /**
   arb(\_: )->Bool -- Eager matching version
   Matches an arbitrary number of arbitrary characters.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  arb( ){ additional pattern matching functions }
   - note: In eager mode, arb() moves cursor to
         the end of the string and backs off one character at a time until the trailing closure succeeds
         or the cursor rewinds all the way back to the starting point.
    - note: In general, arb suffers from very low performance as it almost always forces backtracking in
            order to match the trailing closure. Be very careful when using this; using _lazy version
            is often a good idea.
    - note: No non-consuming version as that doesn't make sense for arb.
   */
    
   public final func arb
   (
      _ tail :PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr
      var result    = false
      var arbCursor = endStr

      // Eager: try the longest match first, then back off one char at a time.

      repeat
      {
         cursor = arbCursor
         result = tailGate( tail )
         if result || arbCursor == saveStart
         {
            break
         }
         haystack.formIndex( before: &arbCursor )
      }
      while true

      return restoreIndexes( result, saveStart, saveEnd )
   } // end arb

    
   /**
   arb_lazy(\_: )->Bool -- Lazy matching version
   Matches an arbitrary number of arbitrary characters.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  arb_lazy( ){ additional pattern matching functions }
   - note: In lazy mode, arb() initially leave cursor alone and then advances it by one character
         position for each tail failure, until reaching the end of the haystack string.
    - note: In general, arb suffers from very low performance as it almost always forces backtracking in
            order to match the trailing closure. Although arb_lazy often performs better than arb(),
            there are still degenerate cases that result in O(2^n) execution time.
    - note: No non-consuming version as that doesn't make sense for arb_lazy.
   */
    
   public final func arb_lazy
   (
      _ tail :PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr
      var result    = false

      // Lazy: try the shortest match first; on failure, grow by one char each time.
      while true
      {
         let attemptStart = cursor
         result = tailGate( tail )
         if result || cursor >= endStr
         {
            break
         }
         // On failure, grab one more character and try again:
         
         incCursor( from: attemptStart )
      }

      return restoreIndexes( result, saveStart, saveEnd )
   } // end arb_lazy

   
   
   /**
   arb(capture:\_: )->Bool -- Eager/capturing  version
   Matches an arbitrary number of arbitrary characters.
 
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  arb( capture:rs ){ additional pattern matching functions }
   - note: In eager mode, arb() moves cursor to
         the end of the string and backs off one character at a time until the trailing closure succeeds
         or the cursor rewinds all the way back to the starting point.
    - note: In general, arb suffers from very low performance as it almost always forces backtracking in
            order to match the trailing closure. Be very careful when using this; using _lazy version
            is often a good idea.
    - note: No non-consuming version as that doesn't make sense for arb.
   */
    
   
   @inline( __always)
   public final func arb
   (
      capture :RefSubstring,
      _ tail  :PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor

      // Tail wrapper: save substring before invoking tail closure.
      
      func tail2() -> Bool
      {
         capture.s = haystack[saveStart..<cursor]
         return tailGate( tail )
      }

      return arb( tail2 )
   } // end arb (capturing version)

   
   
   /**
   arb_lazy(capture:\_: )->Bool -- Lazy/capturing version
   Matches an arbitrary number of arbitrary characters.
 
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  arb_lazy( capture:rs ){ additional pattern matching functions }
   - note: In lazy mode, arb() initially leave cursor alone and then advances it by one character
         position for each tail failure, until reaching the end of the haystack string.
    - note: In general, arb suffers from very low performance as it almost always forces backtracking in
            order to match the trailing closure. Although arb_lazy often performs better than arb(),
            there are still degenerate cases that result in O(2^n) execution time.
    - note: No non-consuming version as that doesn't make sense for arb_lazy.
   */
    
   @inline( __always)
   public final func arb_lazy
   (
      capture :RefSubstring,
      _ tail  :PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor

      // Tail wrapper: save substring before invoking tail closure.
      func tail2() -> Bool
      {
         capture.s = haystack[saveStart..<cursor]
         return tailGate( tail )
      }

      return arb_lazy( tail2 )
   } // end arb_lazy (capturing version)

  
   
   //----------------------------------------------------------------------------------------------------



    /**
   any(\_: )->Bool --
   Matches any single character except newline.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  any( ){ additional pattern matching functions }
   - note: Consider using skip(n) if you want to match a newline, as well.
   */
    
   public final func any
   (
      _ tail :PatClosure = { true }
   ) -> Bool
   {
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
      // Fail on newline:
      
      if haystack[cursor] == "\n" {return false}
      
      // Succeed on anything else:
      
      incCursor()
      return tailGate( tail )
      
   } // end any

    /**
   any_peek(\_: )->Bool -- Non-consuming version
   Matches any single character except newline.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  any_peek( ){ additional pattern matching functions }
   - note: Consider using skip(n) if you want to match a newline, as well.
   */
    
   public final func any_peek
   (
      _ tail :PatClosure = { true }
   ) -> Bool
   {
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
      // Fail on newline:
      
      if haystack[cursor] == "\n" {return false}
      
      // Succeed on anything else. Do not advance
      // cursor as this is a peek operation.
      
      return tailGate( tail )
      
   } // end any_peek

   /**
   any(capture:\_: )->Bool -- Capturing version.
   Matches any single character except newline.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  any( capture:rs ){ additional pattern matching functions }
   - note: Consider using skip(n) if you want to match a newline, as well.
   */
    
   public final func any
   (
      capture  :RefSubstring,
      _ tail   :PatClosure = { true }
   ) -> Bool
   {
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
      // Fail on newline:
      
      if haystack[cursor] == "\n" {return false}
      
      // Capture the matched character:
      
      capture.s = haystack[ cursor...cursor ]
      
      // Succeed on anything else:
      
      incCursor()
      return tailGate( tail )
      
   } // end any

    /**
   any_peek(capture:\_: )->Bool -- Non-consuming/capturing version
   Matches any single character except newline.
 
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (result from execution of trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  any_peek( capture:rs ){ additional pattern matching functions }
   - note: Consider using skip(n) if you want to match a newline, as well.
   */
    
   public final func any_peek
   (
      capture  :RefSubstring,
      _ tail   :PatClosure = { true }
   ) -> Bool
   {
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
      // Fail on newline:
      
      if haystack[cursor] == "\n" {return false}
      
      // Capture matched character:
      
      capture.s = haystack[ cursor...cursor ]
      
      // Succeed on anything else. Do not advance
      // cursor as this is a peek operation.
      
      return tailGate( tail )
      
   } // end any_peek

          
   /**
    nTomAny(n:m:_:) -> Bool --
    Matches **n to m characters**, **excluding newlines** (greedy; will backtrack
    down to `n` as needed to satisfy the tail).

    - parameter n: Minimum number of characters to match (≥ 0).
    - parameter m: Maximum number of characters to match (≥ n).
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Worst case O(m − n + backtracking), dominated by tail behavior.
    - Usage:  nTomAny(n: n, m: m) { additional pattern matching functions }
    - note: This matcher never consumes a newline. If you need to allow newlines,
            prefer `skip(_:)`-based matchers.
    */
   @inline(__always)
   public final func nTomAny
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Validate parameters
      
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr

      var ptr   = cursor
      var count = 0

      // Fast reject: need ≥1 char but already at EOS
      
      if n > 0 && cursor >= endStr
      {
         return false
      }

      // 1) Ensure at least n non-newline characters are present
      
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n" { return false }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // 2) Greedily extend up to m total (still excluding newlines)
      
      while count < m && ptr < endStr && haystack[ptr] != "\n"
      {
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // 3) Try the tail; backtrack from greedy end down to n if needed
      
      var ok = false
      cursor = ptr
      while true
      {
         if tailGate(tail) { ok = true; break }
         if count <= n { break }
         count &-= 1
         decCursor()
      }

      return restoreIndexes(ok, saveStart, saveEnd)
   } // end nTomAny


   /**
    nTomAny_peek(n:m:_:) -> Bool -- Peeking version
    Verifies **n to m characters**, **excluding newlines**, at the current position
    **without consuming input**. Uses greedy selection up to `m`, then backtracks
    down to `n` as needed to satisfy the tail.

    - parameter n: Minimum number of characters to verify (≥ 0).
    - parameter m: Maximum number of characters to verify (≥ n).
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Worst case O(m − n + backtracking), dominated by tail behavior.
    - Usage:  nTomAny_peek(n: n, m: m) { additional pattern matching functions }
    - note: This matcher never verifies across a newline. The cursor is restored
            to its original position regardless of success.
    */
   @inline(__always)
   public final func nTomAny_peek
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Validate parameters
      
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr   // kept for symmetry; we don't modify endStr here

      var ptr   = cursor
      var count = 0

      // Fast reject: need ≥1 char but already at EOS
      if n > 0 && cursor >= endStr
      {
         cursor = saveStart
         return false
      }

      // 1) Ensure at least n non-newline characters are present
      
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n"
         {
            cursor = saveStart
            return false
         }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // 2) Greedily extend up to m total (still excluding newlines)
      
      while count < m && ptr < endStr && haystack[ptr] != "\n"
      {
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // 3) Try the tail; backtrack from greedy end down to n if needed
      
      var ok = false
      cursor = ptr
      while true
      {
         if tailGate(tail) { ok = true; break }
         if count <= n { break }
         count &-= 1
         decCursor()
      }

      // Peeking: restore cursor (and end) unconditionally
      
      cursor = saveStart
      _ = saveEnd  // (kept to mirror non-peek signatures; no change needed)

      return ok
   } // end nTomAny_peek


   /**
    nTomAny_lazy(n:m:_:) -> Bool
    Lazily matches from n to m characters, **excluding newlines**. Tries the
    minimum (n) first and grows one character at a time until the tail succeeds
    or growth hits m/newline/EOS.

    - parameter n: Minimum number of characters to match (≥ 0).
    - parameter m: Maximum number of characters to match (≥ n).
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Depends on the tail; attempts up to (m - n + 1) lengths.
    - Usage:  nTomAny_lazy(n:n, m:m) { additional pattern matching functions }
    - note: This matcher never consumes a newline. If you need to allow newlines,
            prefer `skip(_:)`-based matchers.
    */
   @inline(__always)
   public final func nTomAny_lazy
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Parameter validation
      
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr

      // 1) Ensure there are at least `n` non-newline characters available
      
      var ptr   = cursor
      var count = 0
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n"
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // 2) Start at the minimal length (n), then grow lazily up to m.
      //    Cursor always reflects the current attempted length.
      
      cursor = ptr
      var ok = false
      while true
      {
         // Try the tail at the current length
         
         ok = tailGate(tail)
         if ok { break }

         // Can we grow by one more character?
         
         if count >= m { break }
         if cursor >= endStr || haystack[cursor] == "\n" { break }

         // Grow by one character (still excluding newline)
         
         incCursor()
         count &+= 1
      }

      return restoreIndexes(ok, saveStart, saveEnd)
   } // end nTomAny_lazy

    
   /**
    nTomAny(n:m:capture:_:) -> Bool -- Capturing version
    Greedy match of **n to m characters**, **excluding newlines**. Extends to `m`
    if possible, then backtracks down to `n` as needed to satisfy the tail.
    Captures the **consumed span** for the attempt that satisfies the tail.

    - parameter n: Minimum number of characters to match (≥ 0).
    - parameter m: Maximum number of characters to match (≥ n).
    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Worst case O(m − n + backtracking), dominated by tail behavior.
    - Usage:  nTomAny(n:n, m:m, capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline. If you need to allow newlines,
            prefer `skip(_:)`-based matchers.
    */
   @inline(__always)
   public final func nTomAny
   (
      n        : Int,
      m        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr

      var ptr   = cursor
      var count = 0

      // Ensure at least n non-newline characters are present
      
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n" { return false }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // Greedily extend up to m (still excluding newlines)
      
      while count < m && ptr < endStr && haystack[ptr] != "\n"
      {
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // Try tail; backtrack from greedy end down to n if needed.
      
      var ok = false
      cursor = ptr
      while true
      {
         // Capture the currently consumed span
         
         capture.s = haystack[saveStart..<cursor]

         if tailGate(tail) { ok = true; break }
         if count <= n { break }

         count &-= 1
         decCursor()
      }

      return restoreIndexes(ok, saveStart, saveEnd)
   } // end nTomAny(capturing)



   /**
    nTomAny_peek(n:m:capture:_:) -> Bool -- Peeking + Capturing version
    Verifies **n to m characters**, **excluding newlines**, at the current position
    **without consuming input**. Uses greedy selection up to `m`, then backtracks
    down to `n` as needed to satisfy the tail. Captures the **would-be span**.

    - parameter n: Minimum number of characters to verify (≥ 0).
    - parameter m: Maximum number of characters to verify (≥ n).
    - parameter capture: RefSubstring receiving the inspected text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Worst case O(m − n + backtracking), dominated by tail behavior.
    - Usage:  nTomAny_peek(n:n, m:m, capture: rs) { additional pattern matching functions }
    - note: The cursor is restored to its original position regardless of success.
    */
   @inline(__always)
   public final func nTomAny_peek
   (
      n        : Int,
      m        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr   // symmetry

      var ptr   = cursor
      var count = 0

      // Ensure at least n non-newline characters are present
      
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n"
         {
            cursor = saveStart
            return false
         }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // Greedily extend up to m (still excluding newlines)
      
      while count < m && ptr < endStr && haystack[ptr] != "\n"
      {
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // Try tail; backtrack from greedy end down to n if needed.
      
      var ok = false
      cursor = ptr
      while true
      {
         // Capture the would-be consumed span
         
         capture.s = haystack[saveStart..<cursor]

         if tailGate(tail) { ok = true; break }
         if count <= n { break }

         count &-= 1
         decCursor()
      }

      // Peeking: always restore cursor (and leave endStr unchanged)
      
      cursor = saveStart
      _ = saveEnd

      return ok
   } // end nTomAny_peek(capturing)


   /**
    nTomAny_lazy(n:m:capture:_:) -> Bool -- Capturing version
    Lazily matches from n to m characters, **excluding newlines**. Tries the
    minimum (n) first and grows one character at a time until the tail succeeds
    or growth hits m/newline/EOS. Captures the **consumed span** for the attempt
    that satisfies the tail.

    - parameter n: Minimum number of characters to match (≥ 0).
    - parameter m: Maximum number of characters to match (≥ n).
    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: Attempts up to (m - n + 1) lengths; dominated by tail behavior.
    - Usage:  nTomAny_lazy(n:n, m:m, capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline. If you need to allow newlines,
            prefer `skip(_:)`-based matchers.
    */
   @inline(__always)
   public final func nTomAny_lazy
   (
      n        : Int,
      m        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      guard n >= 0, m >= n else { return false }

      let saveStart = cursor
      let saveEnd   = endStr

      // Ensure at least `n` non-newline chars are available
      
      var ptr   = cursor
      var count = 0
      while count < n
      {
         if ptr >= endStr || haystack[ptr] == "\n"
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         haystack.formIndex(after: &ptr)
         count &+= 1
      }

      // Start at the minimal length (n) and grow lazily
      
      cursor = ptr
      var ok = false
 
      while true
      {
         // Capture the currently consumed span
         
         capture.s = haystack[saveStart..<cursor]

         if tailGate(tail) { ok = true; break }

         // Can we grow by one?
         if count >= m { break }
         if cursor >= endStr || haystack[cursor] == "\n" { break }

         incCursor()
         count &+= 1
      }

      return restoreIndexes(ok, saveStart, saveEnd)
   } // end nTomAny_lazy(capturing)

    

   // MARK: - Any-char (except '\n') convenience families

   // =======================================================
   // zeroOrOneAny family
   // =======================================================

   /**
    zeroOrOneAny(_:) -> Bool --
    Matches **zero or one character**, **excluding newlines**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) before tail.
    - Usage:  zeroOrOneAny { additional pattern matching functions }
    - note: This matcher never consumes a newline. If you need to allow newlines,
            prefer `skip(_:)`-based matchers.
    */
   @inline(__always)
   public final func zeroOrOneAny(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 0, m: 1, tail)
   }

   /**
    zeroOrOneAny_peek(_:) -> Bool -- Peeking version
    Verifies **zero or one character**, **excluding newlines**, **without consuming**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) before tail.
    - Usage:  zeroOrOneAny_peek { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func zeroOrOneAny_peek(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 0, m: 1, tail)
   }

   /**
    zeroOrOneAny_lazy(_:) -> Bool -- Lazy version
    Lazily matches **zero or one character**, **excluding newlines**.
    Tries the minimum (0) first, then grows to 1 if the tail fails.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) attempts before tail.
    - Usage:  zeroOrOneAny_lazy { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrOneAny_lazy(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 0, m: 1, tail)
   }

   /**
    zeroOrOneAny(capture:_:) -> Bool -- Capturing version
    Matches and captures **zero or one character**, **excluding newlines**.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) before tail.
    - Usage:  zeroOrOneAny(capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrOneAny(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 0, m: 1, capture: capture, tail)
   }

   /**
    zeroOrOneAny_peek(capture:_:) -> Bool -- Peeking + Capturing version
    Verifies and captures **zero or one character**, **excluding newlines**, **without consuming**.

    - parameter capture: RefSubstring receiving the inspected text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) before tail.
    - Usage:  zeroOrOneAny_peek(capture: rs) { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func zeroOrOneAny_peek(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 0, m: 1, capture: capture, tail)
   }

   /**
    zeroOrOneAny_lazy(capture:_:) -> Bool -- Lazy + Capturing version
    Lazily matches and captures **zero or one character**, **excluding newlines**.
    Tries the minimum (0) first, then grows to 1 if the tail fails.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1) attempts before tail.
    - Usage:  zeroOrOneAny_lazy(capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrOneAny_lazy(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 0, m: 1, capture: capture, tail)
   }


   // =======================================================
   // zeroOrMoreAny family
   // =======================================================

   /**
    zeroOrMoreAny(_:) -> Bool --
    Matches **zero or more characters**, **excluding newlines**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(m) before tail.
    - Usage:  zeroOrMoreAny { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrMoreAny(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 0, m: .max, tail)
   }

   /**
    zeroOrMoreAny_peek(_:) -> Bool -- Peeking version
    Verifies **zero or more characters**, **excluding newlines**, **without consuming**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(m) before tail.
    - Usage:  zeroOrMoreAny_peek { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func zeroOrMoreAny_peek(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 0, m: .max, tail)
   }

   /**
    zeroOrMoreAny_lazy(_:) -> Bool -- Lazy version
    Lazily matches **zero or more characters**, **excluding newlines**.
    Tries the minimum (0) first, then grows up to `m` as needed.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(m) attempts before tail.
    - Usage:  zeroOrMoreAny_lazy { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrMoreAny_lazy(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 0, m: .max, tail)
   }

   /**
    zeroOrMoreAny(capture:_:) -> Bool -- Capturing version
    Matches and captures **zero or more characters**, **excluding newlines**.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Usage:  zeroOrMoreAny(capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrMoreAny(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 0, m: .max, capture: capture, tail)
   }

   /**
    zeroOrMoreAny_peek(capture:_:) -> Bool -- Peeking + Capturing version
    Verifies and captures **zero or more characters**, **excluding newlines**, **without consuming**.

    - parameter capture: RefSubstring receiving the inspected text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func zeroOrMoreAny_peek(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 0, m: .max, capture: capture, tail)
   }

   /**
    zeroOrMoreAny_lazy(capture:_:) -> Bool -- Lazy + Capturing version
    Lazily matches and captures **zero or more characters**, **excluding newlines**.
    Tries the minimum (0) first, then grows up to `m` as needed.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func zeroOrMoreAny_lazy(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 0, m: .max, capture: capture, tail)
   }


   // =======================================================
   // oneOrMoreAny family
   // =======================================================

   /**
    oneOrMoreAny(_:) -> Bool --
    Matches **one or more characters**, **excluding newlines**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Usage:  oneOrMoreAny { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func oneOrMoreAny(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 1, m: .max, tail)
   }

   /**
    oneOrMoreAny_peek(_:) -> Bool -- Peeking version
    Verifies **one or more characters**, **excluding newlines**, **without consuming**.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Usage:  oneOrMoreAny_peek { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func oneOrMoreAny_peek(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 1, m: .max, tail)
   }

   /**
    oneOrMoreAny_lazy(_:) -> Bool -- Lazy version
    Lazily matches **one or more characters**, **excluding newlines**.
    Tries the minimum (1) first, then grows up to `m` as needed.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Usage:  oneOrMoreAny_lazy { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func oneOrMoreAny_lazy(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 1, m: .max, tail)
   }

   /**
    oneOrMoreAny(capture:_:) -> Bool -- Capturing version
    Matches and captures **one or more characters**, **excluding newlines**.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Usage:  oneOrMoreAny(capture: rs) { additional pattern matching functions }
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func oneOrMoreAny(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: 1, m: .max, capture: capture, tail)
   }

   /**
    oneOrMoreAny_peek(capture:_:) -> Bool -- Peeking + Capturing version
    Verifies and captures **one or more characters**, **excluding newlines**, **without consuming**.

    - parameter capture: RefSubstring receiving the inspected text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func oneOrMoreAny_peek(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: 1, m: .max, capture: capture, tail)
   }

   /**
    oneOrMoreAny_lazy(capture:_:) -> Bool -- Lazy + Capturing version
    Lazily matches and captures **one or more characters**, **excluding newlines**.
    Tries the minimum (1) first, then grows up to `m` as needed.

    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - note: This matcher never consumes a newline.
    */
   @inline(__always)
   public final func oneOrMoreAny_lazy(
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_lazy(n: 1, m: .max, capture: capture, tail)
   }


   // =======================================================
   // nAny family (exact length; no lazy variant makes sense)
   // =======================================================

   /**
    nAny(n:_:) -> Bool --
    Matches **exactly n characters**, **excluding newlines**.

    - parameter n: Exact number of characters to match (≥ 0).
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(n) before tail.
    - Usage:  nAny(n: k) { additional pattern matching functions }
    - note: This matcher never consumes a newline. There is **no lazy variant**
            for `nAny` because the length is fixed; use `nTomAny(n:m:)` if you
            need variable length or lazy behavior.
    */
   @inline(__always)
   public final func nAny(
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: n, m: n, tail)
   }

   /**
    nAny_peek(n:_:) -> Bool -- Peeking version
    Verifies (without consuming) **exactly n characters**, **excluding newlines**.

    - parameter n: Exact number of characters to verify (≥ 0).
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(n) before tail.
    - Usage:  nAny_peek(n: k) { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func nAny_peek(
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: n, m: n, tail)
   }

   /**
    nAny(n:capture:_:) -> Bool -- Capturing version
    Matches and captures **exactly n characters**, **excluding newlines**.

    - parameter n: Exact number of characters to match (≥ 0).
    - parameter capture: RefSubstring receiving the matched text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(n) before tail.
    - Usage:  nAny(n: k, capture: rs) { additional pattern matching functions }
    - note: No lazy variant for `nAny` (length is fixed).
    */
   @inline(__always)
   public final func nAny(
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny(n: n, m: n, capture: capture, tail)
   }

   /**
    nAny_peek(n:capture:_:) -> Bool -- Peeking + Capturing version
    Captures but does not consume **exactly n characters**, **excluding newlines**.

    - parameter n: Exact number of characters to verify (≥ 0).
    - parameter capture: RefSubstring receiving the inspected text.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(n) before tail.
    - Usage:  nAny_peek(n: k, capture: rs) { additional pattern matching functions }
    - note: Peeking variant; input position is restored regardless of success.
    */
   @inline(__always)
   public final func nAny_peek(
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      return nTomAny_peek(n: n, m: n, capture: capture, tail)
   }

   //=====================================================================
   
   

   
   //----------------------------------------------------------------------------------------------------

   // Utility function to quickly scan through a string for a
   // particular character (optimized for ASCII, but Unicode correct):
   
   internal func findCharacter( _ ch :Character ) -> String.Index?
   {
      if cursor >= endStr {return nil}
      
      // Fast path: single ASCII scalar

      if let scalar = ch.unicodeScalars.first,
         ch.unicodeScalars.count == 1,
         scalar.value < 0x80 // Is it ASCII?
      {
         let byte = UInt8(scalar.value)
         var i = cursor
         while i < endStr
         {
            if haystack.utf8[i] == byte
            {
                return i
            }
            haystack.utf8.formIndex(after: &i)
         }
         return nil
      }

      // Fallback: full Unicode comparison

      return haystack[cursor..<endStr].firstIndex(of: ch)
   }
   
   // Case insensitive version:
   
   internal func findCharacterCI( _ ch: Character) -> String.Index?
   {
       // Fast path: single ASCII scalar
       
       if let scalar = ch.unicodeScalars.first,
          ch.unicodeScalars.count == 1,
          scalar.value < 0x80 // Is it ASCII?
       {
           let targetByte = UInt8(scalar.value)
           let targetFolded = // A-Z = 65-90; LC has bit six set
               (targetByte >= 65 && targetByte <= 90) ? targetByte | 0x20 : targetByte

           var i = cursor
           while i < endStr
           {
               let b = haystack.utf8[i]
               let bFolded = (b >= 65 && b <= 90) ? b | 0x20 : b
               if bFolded == targetFolded
               {
                   return i
               }
               haystack.utf8.formIndex(after: &i)
           }
           return nil
       }

       // Fallback: full Unicode case-insensitive match
       
       return haystack.firstIndex
       {
           String($0).compare(String(ch), options: .caseInsensitive) == .orderedSame
       }
   }



   //-----------------------------------------
   //
   // Handle numeric patterns.
   //
   // integer()         - Matches an integer string.
   // floatingPoint()   - Matches a double string.
   // identifier        - Matches a C-style identifier

   // integer-
   //
   // Skips any leading whitespace.
   // Allows + or - prefix.
   // Allows ASCII decimal digits (only)
   // Ends with the first non-digit character
   //  (which it doesn't consume).
   // Converts scanned string to an integer.
   // Fails if the input is not a valid integer
   //  sequence of characters, or there is a
   //  conversion error.
   
   
   /**
   integer( \_:\_: )->Bool --
   Matches a sequence of decimal digits. May have a leading + or - sign.
   
   - parameter r: Int; Stores integer result (on match) by reference in r.i.
   - parameter capture:Substring; Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches a string corresponding to an integer, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  integer( r  ){ additional pattern matching functions }
   */
   
   public final func integer
   (
      _ r         :RefInt,       // Really pass by reference Int
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false

      // Remove leading whitespace:
      
      while    cursor < endStr
            && haystack[cursor].isWhitespace
      {
         // Skip over ws character:
         
         incCursor()
      }
      
      // Save index past whitespace because ws will
      // cause Int(str) to fail:
      
      let intStart   = cursor
      
      // Handle optional leading sign character:
      
      if    cursor < endStr
         && (
                  haystack[cursor] == "-"
               || haystack[cursor] == "+"
            )
      {
         // Skip over sign character:
         
         incCursor()
      }
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
      }
      
      // Convert the string to an integer:
      
      let i :Int? = Int( haystack[intStart..<cursor] )
      if let i
      {
         // Store result away in reference parameter:
         
         r.i = i
         result = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return restoreIndexes( // Bad integer conversion, probably overflow
         false,
         saveStart,
         saveEnd
      )
   }// end integer

   // Capturing version:
   
   public final func integer
   (
      _ r         :RefInt,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false

      // Remove leading whitespace:
      
      while    cursor < endStr
            && haystack[cursor].isWhitespace
      {
         // Skip over ws character:
         
         incCursor()
      }
      
      // Save index past whitespace because ws will
      // cause Int(str) to fail:
      
      let intStart   = cursor
      
      // Handle optional leading sign character:
      
      if    cursor < endStr
         && (
                  haystack[cursor] == "-"
               || haystack[cursor] == "+"
            )
      {
         // Skip over sign character:
         
         incCursor()
      }
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
      }
      
      // Convert the string to an integer:
      
      let i :Int? = Int( haystack[intStart..<cursor] )
      if let i
      {
         // Store result away in reference parameter:
         
         r.i   		= i
         capture.s 	= haystack[intStart..<cursor]
         result 	= tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return restoreIndexes( // Bad integer conversion, probably overflow
         false,
         saveStart,
         saveEnd
      )
   }// end integer


   /**
   floatingPoint( \_:_: )->Bool --
   Matches a sequence corresponding to a floating-point value (in decimal or scientific form).
   May have a leading + or - sign.
   
   - parameter r: Double; Stores double result (on match) by reference in r.d
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches a string corresponding to a double, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  integer( r  ){ additional pattern matching functions }
   - note: regular expression describing floating-point values is
   ````
    ws* [+-] (
                [0-9]+
              | [0-9]+ '.' [0-9]*
              | [0-9]* '.' [0-9]+
             )
    ( [eE] [+-]? [0-9]+)?
   ````
   */
   
   public final func floatingPoint
   (
      _ r         :RefDouble, // Really pass by reference
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      var hasDigit   :Bool = false
      var hasExp     :Bool = false
      
      // Remove leading whitespace:
      
      while    cursor < endStr
            && haystack[cursor].isWhitespace
      {
         // Skip over ws character:
         
         incCursor()
      }
      
      // Save index past whitespace because ws will
      // cause Double(str) to fail:
      
      let dblStart   = cursor
      
      // Handle optional leading sign character:
      
      if    cursor < endStr
         && (
                  haystack[cursor] == "-"
               || haystack[cursor] == "+"
            )
      {
         // Skip over sign character:
         
         incCursor()
      }
      
      // Match zero or more digits:
      
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
         hasDigit = true
      }
      
      // Match an optional decimal point
             
      if    cursor < endStr
         && haystack[cursor] == "."
      {
         // Skip over decimal point character:
         
         incCursor()
      }
      
      // Match zero or more digits (only executes if
      // there is a fractional part):
      
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
         hasDigit = true
      }
       
      // Match an optional 'e' or 'E' character:
             
      if    cursor < endStr
         && (
                  haystack[cursor] == "e"
               || haystack[cursor] == "E"
            )
      {
         // Skip over exponent character:
         
         incCursor()
         
         // Handle optional exponent sign character:
         
         if    cursor < endStr
            && (
                     haystack[cursor] == "-"
                  || haystack[cursor] == "+"
               )
         {
            // Skip over sign character:
            
            incCursor()
         }
         
         // Handle the exponent digits:
         
         while
               cursor < endStr
            && Pattern.decimalDigitsACSet
                  .contains( haystack[cursor] )
         {
            incCursor()
            hasExp = true
         }
         if !hasExp
         {
            // If we've got the e or E and no exponent
            // digits, that's an error:
            
             return restoreIndexes(
               false,
               saveStart,
               saveEnd
            )
         }
      }
      
      // If there were no mantissa digits, that's
      // an error:
      
      if !hasDigit
      {
         return restoreIndexes(
            false,
            saveStart,
            saveEnd
         )
      }
      
      // Convert the string to an double:
      
      let d :Double? = Double( haystack[dblStart..<cursor] )
      if let d
      {
         // Store result away in reference parameter:
         
         r.d   = d
         result = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return restoreIndexes( // Bad double conversion
         false,
         saveStart,
         saveEnd
      )
   }// end floatingPoint
               

   // Capturing version:
   
   public final func floatingPoint
   (
      _ r         :RefDouble,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      // Have to duplicate code because we don't
      // want to capture whitespace :)
      
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      var hasDigit   :Bool = false
      var hasExp     :Bool = false
      
      // Remove leading whitespace:
      
      while    cursor < endStr
            && haystack[cursor].isWhitespace
      {
         // Skip over ws character:
         
         incCursor()
      }
      
      // Save, so we don't capture whitespace:
      
      let afterWS = cursor
      
      // Save index past whitespace because ws will
      // cause Double(str) to fail:
      
      let dblStart   = cursor
      
      // Handle optional leading sign character:
      
      if    cursor < endStr
         && (
                  haystack[cursor] == "-"
               || haystack[cursor] == "+"
            )
      {
         // Skip over sign character:
         
         incCursor()
      }
      
      // Match zero or more digits:
      
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
         hasDigit = true
      }
      
      // Match an optional decimal point
             
      if    cursor < endStr
         && haystack[cursor] == "."
      {
         // Skip over decimal point character:
         
         incCursor()
      }
      
      // Match zero or more digits (only executes if
      // there is a fractional part):
      
      while
            cursor < endStr
         && Pattern.decimalDigitsACSet
               .contains( haystack[cursor] )
      {
         incCursor()
         hasDigit = true
      }
       
      // Match an optional 'e' or 'E' character:
             
      if    cursor < endStr
         && (
                  haystack[cursor] == "e"
               || haystack[cursor] == "E"
            )
      {
         // Skip over exponent character:
         
         incCursor()
         
         // Handle optional exponent sign character:
         
         if    cursor < endStr
            && (
                     haystack[cursor] == "-"
                  || haystack[cursor] == "+"
               )
         {
            // Skip over sign character:
            
            incCursor()
         }
         
         // Handle the exponent digits:
         
         while
               cursor < endStr
            && Pattern.decimalDigitsACSet
                  .contains( haystack[cursor] )
         {
            incCursor()
            hasExp = true
         }
         if !hasExp
         {
            // If we've got the e or E and no exponent
            // digits, that's an error:
            
             return restoreIndexes(
               false,
               saveStart,
               saveEnd
            )
         }
      }
      
      // If there were no mantissa digits, that's
      // an error:
      
      if !hasDigit
      {
         return restoreIndexes(
            false,
            saveStart,
            saveEnd
         )
      }
      
      // Convert the string to an double:
      
      let d :Double? = Double( haystack[dblStart..<cursor] )
      if let d
      {
         // Store result away in reference parameter:
         
         r.d   = d
         capture.s = haystack[ afterWS..<cursor ]
         result = tailGate( tail )
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }
      return restoreIndexes( // Bad double conversion
         false,
         saveStart,
         saveEnd
      )
   }// end floatingPoint
               



   /**
   identifier( \_:_: )->Bool --
   Matches a C-style identifier (alphabetic or underscore, followed by alphanumeric and underscore).
   
   - parameter r: Substring; Stores string result (on match) by reference in r.s
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches a string corresponding to an identifier, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  floatingPoint( r  ){ additional pattern matching functions }
   - note: regular expression for identifier is [a-zA-Z_][a-zA-Z_0-9]*
   */
   
   public final func identifier(
      _ r:RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      
      // Remove leading whitespace:
      
      while    cursor < endStr
            && haystack[cursor].isWhitespace
      {
         // Skip over ws character:
         
         incCursor()
      }
      
      // Save the index of the first ID character:
      
      let firstID = cursor
      
      // Handle first ID character:
      
      if    cursor < endStr
         && Pattern.idStartACSet
               .contains( haystack[cursor] )
      {
         // Skip over first character:
         
         incCursor()
      }
      else
      {
         // Fail if the first non-ws character is not
         // a valid ID first character.
         
         return restoreIndexes(
            false,
            saveStart,
            saveEnd
         )
      }
      
      // Process the remaining characters in the ID
      
      while
            cursor < endStr
         && Pattern.identifierACSet
               .contains( haystack[cursor] )
      {
         incCursor()
      }
      
      // Return the ID in the ref parameter
      
      r.s = haystack[firstID..<cursor]
      
      //Process the tail closure:
      
      result = tailGate( tail )
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )

   }// end identifier
   
   //-----------------------------------------
   //
   // Handle alternation here.
   // choiceOf is really a convenience function.
   // You can actually do alternation using
   // short-circuit Boolean evaluation. For
   // example:
   //    let result=
   //          x.c("a"){
   //             print( "found a" )
   //             return true
   //          }
   //       || x.c( "b" ){
   //             print( "found b" )
   //             return true
   //          }
   //       || x.c( "c" ){
   //             print( "found c" )
   //             return true
   //          }
   // Note: Identical trailing closures must be attached to all alternates.
   //       This is the drawback to this scheme.
   //
   // Result will be true if at least one of the
   // matches suceeded. Due to short-circuit evaluation
   // once one sequence succeeds, the others don't
   // execute.
   //
   // One drawback to this scheme, backtracking may not work properly
   // across alternation using the disjunction operator.
   //
   // If you prefer to use the choiceOf method:
   //
   // Usage:
   //        x.choiceOf(
   //        [
   //           {p.c("a")}, // Default just returns true
   //           {p.c("b")},
   //           {p.c("c")/*{ could have additional patterns here}*/}
   //        ]){
   //          execute this trailing closure
   //          if at least one match succeeds.
   //       }
   
   // choiceOf
   //
   // Handles all the actual alternates.
   // Note that if at least one of the
   // alternates succeeds, this calls
   // the tail closure, which continues
   // processing beyond the alt match.
   //
   // choiceOf properly handles backtracking.
   
   /**
   choiceOf( \_:_: )->Bool --
   Matching function mechanism for handling alternates.
   
   - parameter capture:String; (overloaded version) Places matched string here.
   - parameter alts: [ChoiceType]; Array of matching function closures that provide the alternaties.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if any one of the alternates returns true, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  choiceOf( [array of closures]]  ){ additional pattern matching functions }
   - note: choiceOf is really a convenience function. You can actually do alternation using
      short-circuit Boolean evaluation. For example:
````
      let result=
             x.c("a"){
                print( "found a" )
                return true
             }
          || x.c( "b" ){
                print( "found b" )
                return true
             }
          || x.c( "c" ){
                print( "found c" )
                return true
             }
````
      Result will be true if at least one of the matches suceeded. Due to short-circuit evaluation
      once one sequence succeeds, the others don't execute.
      If you prefer to use the choiceOf method:
      ````
      p.match( "c" )
      {
         p.choiceOf(
            capture:s1,
            [
               {tail in p.s( "a", tail)}, // or just {p.s("a", $0)}
               {tail in p.s( "b", tail)},
               {tail in p.s( "c", tail)}
               /*{ could have additional patterns here}*/
            ]
         )
         {
            This is the "tail" code.
            Execute this trailing closure
            if at least one match succeeds.
         }
      }
     ````
   */
 

   public final func choiceOf
   (
      _ alts   :ChoiceType,
      _ tail   :PatClosure = {true}
   )->Bool
   {
       let tailCopy   = tail
       let saveStart  = cursor
       let saveEnd    = endStr
       var result     = false
      
       for pat in alts
       {
         let saveStartLcl  = cursor
         let saveEndLcl    = endStr
         
         result =
               !failFence 
            && pat( tailCopy )
            && !failFence
         if result {break}

         // Restore indexes if alternate match failed:
         
         cursor  = saveStartLcl
         endStr    = saveEndLcl
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end choiceOf
   
   // Capturing version:
   
   public final func choiceOf
   (
      _ alts   :ChoiceType,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
       let saveStart  = cursor
       let saveEnd    = endStr
       var result     = false
       
         func tail2()->Bool
         {
            capture.s = haystack[ saveStart..<cursor ]
            return tailGate( tail )
         }
      
       for pat in alts
       {
         let saveStartLcl  = cursor
         let saveEndLcl    = endStr
         
         result = pat( tail2 )
         if result {break}

         // Restore indexes if alternate match failed:
         
         cursor    = saveStartLcl
         endStr    = saveEndLcl
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end choiceOf
   
            

   /**
    atomicChoice(_:_: ) -> Bool --
    Atomic alternation `(?> A | B | C )`. Tries alternatives in order.
    Once one alternative succeeds, it commits; if the trailing `tail` fails,
    the function returns false without trying later alternatives.

    - parameter alts: Alternatives as `(PatClosure)->Bool`.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool
    */
    
   @inline(__always)
   public final func atomicChoiceOf
   (
      _ alts : [(PatClosure) -> Bool],
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      for alt in alts
      {
         let save  = cursor
         var after = cursor
         if alt({ after = cursor; return true })
         {
            cursor = after
            return tailGate(tail)   // commit to this branch; no fallback to others
         }
         cursor = save
      }
      return false
   }


   /**
    consumeWhile_possessive(_:_: ) -> Bool --
    Consumes while `pred` is true (maximal munch) and runs the tail. Does not
    maintain backtracking points inside the consumed span.

    - parameter pred: Predicate over the next Character.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool
    */
    
   @inline(__always)
   public final func consumeWhile_possessive(
      _ pred : (Character) -> Bool,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      while cursor < endStr, pred(haystack[cursor]) { incCursor() }
      if cursor == start { return false }
      return tailGate(tail)       // no shrinking on failure
   }

   
} // end class Pattern


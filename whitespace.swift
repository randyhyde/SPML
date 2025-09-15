//
//  whitespace.swift
//  SPML

import Foundation

extension Pattern
{
   
   //-----------------------------------------
   //
   // Handle whitespacehere.
   //
   // ws()           - Matches a single ws char.
   // wsOrEOS()      - Matches a single ws char or end of string.
   // wsThenEOS()    - Matches zero or more ws at end of string.
   // peekWS()       - Checks for ws w/o consuming it.
   // upToWS()       - Skips all chars to first ws.
   // zeroOrOneWS()  - Matches optional ws char.
   // zeroOrMoreWS() - Matches any amount of ws.
   // oneOrMoreWS()  - Matches 1 or more ws.
   // nTomWS()       - Matches n...m ws chars.
   
   // Fast check for whitespace (Unicode safe, but fast
   // for ASCII):
   
   @inline( __always )
   func isWhitespaceASCII(_ b: UInt8) -> Bool
   {
       // ASCII: space, tab, LF, VT, FF, CR
       return b == 32 || (b >= 9 && b <= 13)
   }

   @inline( __always )
   func isWhitespace(_ u: Unicode.Scalar) -> Bool
   {
       let v = u.value
       if v < 0x80
       {
           return isWhitespaceASCII(UInt8(v))
       }

       // Unicode fallback:
       // First ask Foundation’s set; then cover additional space-like scalars.
       
       if CharacterSet.whitespacesAndNewlines.contains(u)
       {
           return true
       }

       // Common extra Unicode spaces (safety net):
       switch v
       {
           case 0x00A0,       // NO-BREAK SPACE
                0x1680,       // OGHAM SPACE MARK
                0x180E,       // MONGOLIAN VOWEL SEPARATOR (deprecated but seen)
                0x2000...0x200A, // EN QUAD .. HAIR SPACE
                0x202F,       // NARROW NO-BREAK SPACE
                0x205F,       // MEDIUM MATHEMATICAL SPACE
                0x3000:       // IDEOGRAPHIC SPACE
               return true
           default:
               return false
       }
   }

   @inline( __always )
   func isWhitespace(_ ch: Character) -> Bool
   {
       // Fast path if single scalar
       if let s = ch.unicodeScalars.first, ch.unicodeScalars.count == 1
       {
           return isWhitespace(s)
       }
       // Multi-scalar grapheme: treat as whitespace only if all scalars are
       // whitespace:
       
       return ch.unicodeScalars.allSatisfy { isWhitespace($0) }
   }

   
   /**
   ws(\_: )->Bool --
   Matches a single whitespace character.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  ws( ){ additional pattern matching functions }
   */
   
   public final func ws
   (
   		_ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool

      // see if the current character matches:
      
      result =
            cursor < endStr
         && isWhitespace( haystack[cursor] )
         
      if result
      {
         incCursor()
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end ws (single character)
    
   /**
   ws(capture:\_: )->Bool --
   Matches a single whitespace character. Captures matched character.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  ws( capture:capture ){ additional pattern matching functions }
   */
   
   public final func ws
   (
         capture     :RefSubstring,
   		_ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool

      // see if the current character matches:
      
      result =
            cursor < endStr
         && isWhitespace( haystack[cursor] )
         
      if result
      {
         capture.s = haystack[ saveStart...saveStart ]
         incCursor()
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end ws (capturing)
         

 
 
   /**
   ws_peek(\_: )->Bool --
   Looks ahead for a single whitespace character. Does not consume the whitespace
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  ws_peek( ){ additional pattern matching functions }
   */
   
   public final func ws_peek
   (
      _ tail   :PatClosure = {true}
   )->Bool
   {
      // see if the current character matches:
      
      if    cursor < endStr
         && isWhitespace( haystack[cursor] )
      {
         return tailGate( tail )
      }
      return false

   } // end ws_peek
   
   /**
   ws_peek(capture:\_: )->Bool --
   Looks ahead for a single whitespace character. Does not consume the whitespace
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  ws_peek( capture:capture ){ additional pattern matching functions }
   */
   
   public final func ws_peek
   (
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && isWhitespace( haystack[cursor] )
      
      if result
      {
         capture.s = haystack[saveStart...saveStart]
         result = tailGate( tail )
      }
      return result
   } // end ws_peek (capturing)
   
   
   //------------------------------------------------------------------------
   
   /**
   nTomWS( n:m:\_: )->Bool --
   Matches between n and m whitespace characters.
   
   - parameter n: Int; Minimum number of whitespace characters to match.
   - parameter m: Int; Maximum number of whitespace characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWS( n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m whitespace characters.
         Begins by matching n whitespace chars. Then, for eager evaluation, it matches
         up to the mth whitespace character (backing off when backtracking occurs).
   */
   
//   public final func nTomWS
//   (
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let saveEnd          = endStr
//      var chCnt      :Int  = 0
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
//            result = cursor < endStr && isWhitespace( haystack[cursor] )
//            if result
//            {
//               incCursor()
//               chCnt &+= 1
//               result = chCnt < n
//            }
//         } while result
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
//      fence = chCnt
//      
//      // Handle eager matching here:
//      
//      // If we matched at least n strings, see
//      // if we can match up to m additional strings:
//      
//      if result
//      {
//         if n < m    // n==m is a special case, handled above
//         {
//            repeat
//            {
//                  result = cursor < endStr && isWhitespace( haystack[cursor] )
//                  if result   // True if matched.
//                  {
//                     incCursor()
//                     chCnt = chCnt + 1
//                     result = chCnt < m
//                  }
//            } while result
//            result = true // Because we've match at least n so far.
//         } // endif n<m
//                    
//         if result
//         {
//            // If we've matched at least n strings, things
//            // are looking good so far...
//            
//           repeat
//            {
//               // Match the pattern following nTomStr;
//               // If it fails, we made need to backtrack
//               // to as few as n matched strings:
//               
//               result = tailGate( tail )
//               if !result
//               {
//                  // backtracking has to occur:
//                  
//                  chCnt -= 1
//                  if chCnt >= fence
//                  {
//                     decCursor()
//                  } // endif
//               } // endif !result
//            } while !result && chCnt >= fence
//            
//         } // endif result
//      } // endif result
//      result = result && chCnt >= fence && !failFence
//
//      
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end nTomWS

   public final func nTomWS
   (
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = { true }
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "Expected 0<=n<=m in nTomWS" )
      
      // Save/restore state no matter how we exit
      
      let saveStart = cursor
      let saveEnd   = endStr

      // Fast path: nothing required and nothing allowed (n==0 && m==0)
      // Just try the tail where we are.
      
      if n == 0 && m == 0
      {
         let ok = tailGate(tail) && !failFence
         return restoreIndexes(ok, saveStart, saveEnd)
      }

      var count = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while count < n
      {
         guard cursor < endStr, isWhitespace(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2: greedy up to m ----
      // If n == m, skip this loop entirely.
      
      while count < m, cursor < endStr, isWhitespace(haystack[cursor])
      {
         incCursor()
         count &+= 1
      }

      // ---- Phase 3: run tail; if it fails, backtrack down to the fence (n) ----
      // Invariant: we've consumed 'count' whitespace chars, with count in [n, m].
      // Try tail; if it fails, step one char back and try again, as long as count > n.
      // (Fence is effectively 'n' — we never go below it.)
      
      while true
      {
         if tailGate(tail)
         {
            // Success with current count
            
            let ok = !failFence
            return restoreIndexes(ok, saveStart, saveEnd)
         }

         // Need to backtrack; if we've reached the fence, it's a real failure.
         
         guard count > n else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         // Back up one consumed whitespace and try tail again.
         
         decCursor()
         count &-= 1
      }
   }



   /**
   nTomWS_lazy(\_:n:m:howAggressive:\_: )->Bool --
   Matches between n and m copies of a whitespace character. Lazy evaluation.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWS_lazy( n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */

   public final func nTomWS_lazy
   (
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors: negative bounds or impossible range
      
      assert(n >= 0 && m >= 0, "nTomWS_lazy requires non-negative bounds")
      assert(n <= m, "nTomWS_lazy requires n ≤ m")

      var count = 0

      // ---- Phase 1: satisfy minimum n ----
      
      while count < n
      {
         guard cursor < endStr, isWhitespace(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2: lazily attempt tail first; only consume more if tail fails ----
      
      while true
      {
         if tailGate(tail)
         {
            let ok = !failFence
            return restoreIndexes(ok, saveStart, saveEnd)
         }

         // Tail failed; if we've reached m, we cannot consume more => fail
         
         guard count < m else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         // Consume one more whitespace and retry tail
         
         guard cursor < endStr, isWhitespace(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }
   }


   
   /**
   nTomWS_peek(n:m:howAggressive:\_: )->Bool --
   Matches between n and m copies of a whitespace character. Eager evaluation only applies to peeking.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_peek( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomWS_peek
   (
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomWS_peek requires non-negative bounds")
      assert(n <= m,            "nTomWS_peek requires n ≤ m")

      var count = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while count < n
      {
         guard cursor < endStr, isWhitespace(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2: greedily extend up to m (eager) ----
      
      while count < m, cursor < endStr, isWhitespace(haystack[cursor])
      {
         incCursor()
         count &+= 1
      }

      // ---- Phase 3: peek semantics: restore, then run tail once (no backtracking) ----
      
      cursor = saveStart
      let ok = tailGate(tail)

      return restoreIndexes(ok, saveStart, saveEnd)
   }

   
   /**
   nTomWS(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a whitespace character. Captures matched characters. Eager evaluation
   
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWS( n:n, m:m, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m whitespace characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline( __always )
   public final func nTomWS
   (
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            let end = cursor
            
            capture.s =  haystack[ saveStart..<end]
            return tailGate( tail )
         }

      return nTomWS( n:n, m:m, tail2 )
         
   } // end nTomWS (capturing)
   
   /**
   nTomWS_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter. Captures matched characters. Lazy evaluation
   
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWS_lazy( ch, n:n, m:m, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Matches up to m only if backtracking occurs.
   */
   
   @inline( __always )
   public final func nTomWS_lazy
   (
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomWS_lazy( n:n, m:m, tail2 )
         
   } // end nTomWS_lazy   
  
   /**
   nTomWS_peek(n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character. Eager evaluation only applies to peeking.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWS_peek( n:n, m:m, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomWS_peek // capturing version
   (
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            cursor      = saveStart
            return tailGate( tail )
         }

      return nTomWS( n:n, m:m, tail2 )
   } // end nTomWS_peek (capturing version)
    
  
  
   //------------------------------------------------------------------------
   
   /**
   zeroOrOneWS( \_: )->Bool --
   Optionally matches a whitespace character
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS( ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */
   
   public final func zeroOrOneWS
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS(
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneWS
   
   /**
   zeroOrOneWS_lazy( \_: )->Bool --
   Optionally matches a whitespace character. Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS(  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */
   
   public final func zeroOrOneWS_lazy
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_lazy(
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneWS_lazy
   
   /**
   zeroOrOneWS_peek( \_: )->Bool --
   Optionally matches a whitespace character. Does not consume matched characters.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS(  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */
   
   public final func zeroOrOneWS_peek
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_peek(
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneWS_peek
   
   /**
   zeroOrOneWS( capture:\_: )->Bool --
   Optionally matches a whitespace character. Captures matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS( ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */
   
   public final func zeroOrOneWS
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS(
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneWS
   
   
   /**
   zeroOrOneWS_lazy( capture:\_: )->Bool --
   Optionally matches a whitespace character. Captures matched text. Lazy matching.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS( ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */
   
   public final func zeroOrOneWS_lazy
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_lazy(
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneWS_lazy
   
   
   /**
   zeroOrOneWS_peek( capture:\_: )->Bool --
   Optionally matches a whitespace character. Does not consume matched characters.
   Captures matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneWS_peek( capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=1.
   */

   public final func zeroOrOneWS_peek
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_peek(
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneWS_peek


   //--------------------------------------------------------------------------
   
   /**
   zeroOrMoreWS( \_: )->Bool --
   Optionally matches zero or more whitespace characters.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS(  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS(
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreWS
   
   /**
   zeroOrMoreWS_lazy( \_: )->Bool --
   Optionally matches zero or more whitespace characters. Lazy matching.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS_lazy(  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS_lazy
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_lazy(
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreWS_lazy
   
   
   /**
   zeroOrMoreWS_peek( \_: )->Bool --
   Optionally matches zero or more whitespace characters. Does not consume matched chars.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS_peek(  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS_peek
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_peek(
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreWS_peek
   
   /**
   zeroOrMoreWS( capture:\_: )->Bool --
   Optionally matches zero or more whitespace characters.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS(  capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
         
      return nTomWS(
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreWS
   
   /**
   zeroOrMoreWS_lazy( capture:\_: )->Bool --
   Optionally matches zero or more whitespace characters. Lazy matching.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS_lazy( capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS_lazy
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
         
      return nTomWS_lazy(
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreWS_lazy
   
   /**
   zeroOrMoreWS_peek( capture:\_: )->Bool --
   Optionally matches zero or more whitespace characters. Does not consume matched chars.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreWS_peek( capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=0 and m=Int.max.
   */
   
   public final func zeroOrMoreWS_peek
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
         
      return nTomWS_peek(
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreWS_peek
   

   //-------------------------------------------------------------------------
   
     
   /**
   oneOrMoreWS( \_: )->Bool --
   Optionally matches one or more whitespace characters.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreWS(   ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS(
               n              :1,
               m              :Int.max,
               tail
          )
   } // end oneOrMoreWS
   
   
   /**
   oneOrMoreWS_lazy( \_: )->Bool --
   Optionally matches one or more whitespace characters. Lazy matching
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreWS_lazy(   ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS_lazy
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS_lazy(
               n              :1,
               m              :Int.max,
               tail
          )
   } // end oneOrMoreWS_lazy
   
   
   /**
   oneOrMoreWS_peek( \_: )->Bool --
   Optionally matches one or more whitespace characters. Does not consume matching text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreWS_peek(   ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS_peek
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS_peek(
               n              :1,
               m              :Int.max,
               tail
          )
   } // end oneOrMoreWS_peek
   
   
   /**
   oneOrMoreWS( capture:\_: )->Bool --
   Optionally matches one or more whitespace characters.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreWS( capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS(
               n              :1,
               m              :Int.max,
               capture        :capture,
               tail
          )
   } // end oneOrMoreWS

  
   /**
   oneOrMoreWS_lazy( capture:\_: )->Bool --
   Optionally matches one or more whitespace characters. Lazy matching. Captures matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  _lazy( capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS_lazy
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS_lazy(
               n              :1,
               m              :Int.max,
               capture        :capture,
               tail
          )
   } // end oneOrMoreWS_lazy

  
   /**
   oneOrMoreWS_peek(  capture:\_: )->Bool --
   Optionally matches one or more whitespace characters. Does not consume matching text.
   Captures matching text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreWS_peek( capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomWS call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreWS_peek
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWS_peek(
               n              :1,
               m              :Int.max,
               capture        :capture,
               tail
          )
   } // end oneOrMoreWS_peek


   //-------------------------------------------------------------------------
   
   /**
   nWS( n:\_: )->Bool --
   Matches exactly n whitespace characters

   - parameter n:Int; Number of whitespace characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nWS( n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   public final func nWS // Match between n and m characters
   (
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS(
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nWS
   
   
   
   /**
   nWS_peek( n:\_: )->Bool --
   Matches exactly n whitespace characters. Does not consume matched text.

   - parameter n:Int; Number of whitespace characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nWS_peek( n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   public final func nWS_peek // Match between n and m characters
   (
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_peek(
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nWS_peek
   
   
   


   /**
   nWS( n:capture:\_: )->Bool --
   Matches exactly n whitespace characters. Captures matched text.

   - parameter n:Int; Number of whitespace characters to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nWS( n:n, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   public final func nWS // Match between n and m characters
   (
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS(
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nWS
   
   
   /**
   nWS_peek( n:capture:\_: )->Bool --
   Matches exactly n whitespace characters. Captures matched text.

   - parameter n:Int; Number of whitespace characters to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nWS( n:n, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   public final func nWS_peek // Match between n and m characters
   (
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomWS_peek(
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nWS_peek
   


   //------------------------------------------------------------------------
   
     
   /**
   upToWS(\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Does not consume the whitespace.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS( ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func upToWS
   (
       _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
             
      // Note that this code has not consumed the
      // matched character at this point.
      
     result = false // In case the loop did not match.
     if cursor < endStr // True if the loop matched.
      {
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToWS
   

   /**
   upToWS_peek(\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Does not consume anything.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS_peek( ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func upToWS_peek
   (
       _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
     result = false // In case the loop did not match.
     if cursor < endStr // True if the loop matched.
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToWS_peek
   
   
   /**
   upToWS(capture:\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Does not consume the whitespace.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS( capture:capture ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func upToWS
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = false // In case the loop did not match.
      if cursor < endStr // True if the loop matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToWS
   
    
   /**
   upToWS_peek(capture:\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Does not consume anything.
   Captures matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS_peek( capture:capture )){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func upToWS_peek
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
     result = false // In case the loop did not match.
     if cursor < endStr // True if the loop matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToWS_peek
   


   //--------------------------------------------------------------------------
   
   /**
   thruWS(\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Consumes the single whitespace.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS( ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func thruWS
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      result = cursor < endStr   // True if matched WS
      incCursor( result ) // Consume the whitespace
       
     if result
      {
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruWS
   
   /**
   thruWS_peek(\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Consumes no text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  thruWS_peek( ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func thruWS_peek
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      result = cursor < endStr   // True if matched WS
      incCursor( result ) // Consume the whitespace
       
      if result
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruWS_peek
   
   // Capturing version:
   
   /**
   thruWS(capture:\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Consumes the single whitespace.
   Captures matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  upToWS( capture:capture ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func thruWS
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      result = cursor < endStr   // True if matched WS
      incCursor( result ) // Consume the whitespace
       
     if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruWS
   
   /**
   thruWS_peek(capture:\_: )->Bool --
   Skips over all characters until it finds a whitespace character. Consumes no text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  thruWS_peek( capture:capture  ){ additional pattern matching functions }
   - note: Fails if it doesn't find any whitespace.
   */

   public final func thruWS_peek
   (
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !haystack[cursor].isWhitespace
      {
         incCursor()
      }
      result = cursor < endStr   // True if matched WS
      incCursor( result ) // Consume the whitespace
       
      if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruWS_peek
   


   //------------------------------------------------------------------------------------------------------
   //
   // Miscellaneous whitespace functions

   /**
   wsThenEOS(\_: )->Bool --
   Matches zero or more whitespace characters followed by the end of string (EOS).
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  ws( ){ additional pattern matching functions }
   */
   
   public final func wsThenEOS
	(
		_ tail		:PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr

      // Skip past whitespace chars and
      // then check for EOS:
      
      var result 	=
         zeroOrMoreWS(
            {true}
         )
		result 		= result && cursor == endStr		// Check for EOS
		result		= result && tailGate(tail)       // Execute trailing closure
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end wsThenEOS
   
   public final func peekwsThenEOS
	(
		_ tail		:PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr

      // Skip past whitespace chars and
      // then check for EOS. Note: use
      // consuming zeroOrMoreWS in order
      // to find EOS:
      
      var result 	= zeroOrMoreWS()
		result 		= result && cursor == endStr		// Check for EOS
      
      // Because this is "peek" we need to reset
      // cursor before calling tail:
      
      cursor      = saveStart
		result		= result && tailGate(tail)       // Execute trailing closure
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end peekwsThenEOS
   
   // Capturing version:
   
   public final func wsThenEOS
	(
		capture		:RefSubstring,
		_ tail		:PatClosure = {true} 
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr

      // Skip past whitespace chars and
      // then check for EOS:
      
      var result 	= zeroOrMoreWS()
		result 		= result && cursor == endStr		// Check for EOS

      capture.s   = haystack[ saveStart..<endStr]
		result		= tailGate(tail)          			// Execute trailing closure
  
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end wsThenEOS
   

   
   public final func peekwsThenEOS
	(
		capture		:RefSubstring,
		_ tail		:PatClosure = {true} 
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr

      // Skip past whitespace chars and
      // then check for EOS:
      
      var result 	= zeroOrMoreWS()
		result 		= result && cursor == endStr		// Check for EOS
      cursor      = saveStart
      capture.s   = haystack[ saveStart..<endStr]
		result		= tailGate(tail)          			// Execute trailing closure
  
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end peekwsThenEOS
   

      
     /**
   wsOrEOS(\_: )->Bool --
   Looks ahead for a single whitespace character or end of string. Does not consume the whitespace
    if it matches whitespace
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  peekWSorEOS( ){ additional pattern matching functions }
   */
   

   
   public final func wsOrEOS
	(
		_ tail:PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false

      // Skip past whitespace char and
      // then check for EOS:
      
      result = cursor == endStr
      if !result
      {
         result = haystack[cursor].isWhitespace
         incCursor( result )
      }
      
      // If matched, handle tail closure:
      
      result =  result && tailGate( tail )
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end wsOrEOS
      
   
   public final func peekWSOrEOS
	(
		_ tail:PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false

      // Skip past whitespace char and
      // then check for EOS:
      
      result = cursor == endStr
      if !result
      {
         result = haystack[cursor].isWhitespace
      }
      
      // If matched, handle tail closure:
      
      result =  result && tailGate( tail )
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end peekwsOrEOS
      
   /**
   wsOrEOS(capture:\_: )->Bool --
   Matches a single whitespace character or the end of string (EOS).
   Captures matched text
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  wsOrEOS( capture:capture ){ additional pattern matching functions }
   */

   
   public final func wsOrEOS
	(
		capture	   :RefSubstring,
		_ tail:PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var end        = endStr
      var result     :Bool = false

      // Skip past whitespace char and
      // then check for EOS:
      
      result = cursor == endStr
      if !result
      {
         result = haystack[cursor].isWhitespace
         incCursor( result )
      }
      
      // If matched, handle tail closure:
      
      capture.s = haystack[ saveStart..<cursor]
      result = result && tailGate( tail )
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end wsOrEOS
      
   
      
   /**
   wsOrEOS_peek(capture:\_: )->Bool --
   Matches a single whitespace character or the end of string (EOS).
   Captures matched text
   Does not consume text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if whitespace and EOS, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  wsOrEOS_peek( capture:capture ){ additional pattern matching functions }
   */

   
   public final func wsOrEOS_peek
	(
		capture	   :RefSubstring,
		_ tail      :PatClosure = {true}
	)->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var end        = endStr
      var result     :Bool = false

      // Skip past whitespace char and
      // then check for EOS:
      
      result = cursor == endStr
      if !result
      {
         result = haystack[cursor].isWhitespace
         incCursor( result )
      }
      
      // If matched, handle tail closure:
      
      capture.s = haystack[ saveStart..<cursor]
      cursor = saveStart
      result = result && tailGate( tail )
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end wsOrEOS_peek
      
   
 
   //------------------------------------------------------------------------
   
   // ASCII-only variants:
   
   @inline(__always)
   public final func ws_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      guard cursor < endStr else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      let byte = haystack[cursor].asciiValue!
      if isWhitespaceASCII(byte)
      {
         incCursor()
         let ok = tailGate(tail)
         return restoreIndexes(ok, saveStart, saveEnd)
      }

      return restoreIndexes(false, saveStart, saveEnd)
   }
   
   public final func wsOrEOS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Case 1: at end of string → succeed
      if cursor >= endStr
      {
         let ok = tailGate(tail)
         return restoreIndexes(ok, saveStart, saveEnd)
      }

      // Case 2: check for ASCII whitespace
      if let byte = haystack[cursor].asciiValue, isWhitespaceASCII(byte)
      {
         incCursor()
         let ok = tailGate(tail)
         return restoreIndexes(ok, saveStart, saveEnd)
      }

      // Case 3: neither EOS nor whitespace
      
      return restoreIndexes(false, saveStart, saveEnd)
   }

   public final func wsThenEOS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Consume as many ASCII whitespace characters as possible
      while cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      {
         incCursor()
      }

      // Must be at EOS now
      guard cursor == endStr else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }
   
   public final func wsThenEOS_ascii_peek
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      var lookahead = cursor

      // Walk over ASCII whitespace without consuming real cursor
      
      while lookahead < endStr,
            let byte = haystack[lookahead].asciiValue,
            isWhitespaceASCII(byte)
      {
         lookahead = haystack.index( after:lookahead )
      }

      // Valid only if we've reached EOS
      guard lookahead == endStr else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      // Since this is a peek, restore cursor before calling tail
      cursor = saveStart
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }


   public final func ws_ascii_peek
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // At EOS? Then not a whitespace
      guard cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      // Peek: restore cursor before tail
      cursor = saveStart
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   public final func upToWS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Consume until whitespace or EOS
      while cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            !isWhitespaceASCII(byte)
      {
         incCursor()
      }

      // Fail if we stopped because of EOS (no whitespace found)
      guard cursor < endStr else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      // At this point, cursor points to first ASCII whitespace
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   public final func thruWS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Consume until whitespace or EOS
      
      while cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            !isWhitespaceASCII(byte)
      {
         incCursor()
      }

      // Must see at least one whitespace char
      
      guard cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      // Consume that first whitespace, too
      
      incCursor()

      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   public final func zeroOrOneWS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      if cursor < endStr,
         let byte = haystack[cursor].asciiValue,
         isWhitespaceASCII(byte)
      {
         // Consume one whitespace
         incCursor()
      }

      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   public final func zeroOrMoreWS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Consume as many ASCII whitespace chars as possible
      while cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      {
         incCursor()
      }

      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }


   public final func oneOrMoreWS_ascii
   (
      _ tail :PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      var count = 0

      // Consume at least one ASCII whitespace
      
      while cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      {
         incCursor()
         count &+= 1
      }

      // Fail if none were consumed
      
      guard count > 0 else
      {
         return restoreIndexes(false, saveStart, saveEnd)
      }

      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }


   public final func nTomWS_ascii
   (
      n     : Int,
      m     : Int,
      _ tail: PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomWS_ascii requires non-negative bounds")
      assert(n <= m,            "nTomWS_ascii requires n ≤ m")

      var count = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while count < n
      {
         guard cursor < endStr,
               let byte = haystack[cursor].asciiValue,
               isWhitespaceASCII(byte)
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2: greedily extend up to m ----
      
      while count < m,
            cursor < endStr,
            let byte = haystack[cursor].asciiValue,
            isWhitespaceASCII(byte)
      {
         incCursor()
         count &+= 1
      }

      // ---- Phase 3: run tail ----
      
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   @inline(__always)
   public final func nWS_ascii
   (
      n     : Int,
      _ tail: PatClosure = { true }
   )->Bool
   {
      return nTomWS_ascii(n: n, m: n, tail)
   }

 

} // extension Pattern


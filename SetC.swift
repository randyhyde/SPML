//
//  SetC.swift
//  SPML


//--------------------------------------------
//
// Unicode character set functions.
// Used to initialize a Set<Character>
// with a single character or the characters
// from a string.

public typealias SetC = Set<Character>
extension SetC
{
   /**
   SetC.init( ch ) --
   Creates a singleton Set<Character> containing ch.
   
   - parameter ch: Character
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  someSetVar = SetC( ch ).
   */

   public init( ch:Character )
   {
      self = [ch]
   }
   
   /**
   SetC.init( str ) --
   Creates a  Set<Character> containing all the characters in s.
   
   - parameter str: String
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  someSetVar = Cset( s ).
   */
   
   public init( str:String )
   {
      self = []
      for ch in str
      {
         self.update( with: ch )
      }
   }
} // extension SetC


extension Pattern
{
   /**
   oneSetC(\_:\_: )->Bool --
   Matches a single character from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneSetC( cs  ){ additional pattern matching functions }
   */
    
   @inline(__always)
   public final func oneSetC
   (
      _ cs   : SetC,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      guard cs.contains(ch) else
      {
         return false
      }

      incCursor()
      if tailGate(tail)
      {
         return true
      }

      cursor = start
      return false
   }


   /**
   oneSetC(\_:capture:\_: )->Bool --
   Matches a single character from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneSetC( cs, capture:capture  ){ additional pattern matching functions }
   */

   @inline(__always)
   public final func oneSetC
   (
      _ cs        : SetC,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      guard cs.contains(ch) else
      {
         return false
      }

      capture.s = haystack[start...start]
      incCursor()
      if tailGate(tail) {return true}

      cursor = start
      return false
   }


  /**
   oneSetC_peek(\_:\_: )->Bool --
   Peeks one character ahead to match a character from a character set,
   without consuming it during the match.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if cs matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneSetC_peek( cs  ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func oneSetC_peek
   (
      _ cs   : SetC,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      guard cs.contains(ch) else
      {
         return false
      }

      return tailGate(tail)
   }


  /**
   oneSetC_peek(\_:capture:\_: )->Bool --
   Peeks one character ahead to match a character from a character set,
   without consuming it during the match.
   
   - parameter cs: SetC; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if cs matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneSetC_peek( cs, capture:capture ){ additional pattern matching functions }
   */
   


   @inline(__always)
   public final func oneSetC_peek
   (
      _ cs        : SetC,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      guard cs.contains(ch) else
      {
         return false
      }
      let saveStart = cursor

      capture.s = haystack[saveStart...saveStart]
      return tailGate(tail)
      
   }


   //-----------------------------------------------------------------------
   
   /**
   nTomSetC(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the SetC.
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
//   public final func nTomSetC
//   (
//      _ cs           :SetC,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let saveEnd          = endStr
//      var charCnt    :Int  = 0
//      var fence      :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n characters (done for both
//      // eager and lazy matching):
//      
//      if n > 0
//      {
//         repeat
//         {
//            result =
//                  cursor < endStr
//               && cs.contains( haystack[cursor] )
//               
//            if result
//            {
//               charCnt += 1
//               incCursor()
//            }
//
//         } while result && charCnt < n
//      } // endif
// 
//      
//      // If we fail to match at least n copies from the cset,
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
//      fence = charCnt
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
//               result =
//                     cursor < endStr
//                  && cs.contains( haystack[cursor] )
//                  
//               if !result {break}
//               charCnt += 1
//               incCursor()
//
//            } while result && charCnt < m
//            result = true // Because we've match at least n so far.
//         } // endif n<m
//
//         // If we are not consuming, backtracking doesn't
//         // make sense. Just accept match of up to m strings:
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
//                  charCnt -= 1
//                  if charCnt >= fence
//                  {
//                     decCursor()
//                  } // endif
//               } // endif !result
//            } while !result && charCnt >= fence
//            
//         } // endif result
//      } // endif result
//      result = result && charCnt >= fence && !failFence
//      
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )   } // end nTomSetC


   public final func nTomSetC
   (
      _ cs   : SetC,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomSetC: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return cs.contains(haystack[cursor])
         }

      var count = 0

      // 1) Consume at least n characters from the set
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Greedily extend up to m total
      
      while count < m, hit()
      {
         incCursor()
         count &+= 1
      }

      // 3) Try the tail; backtrack down to n if needed
      
      var ok = false
      while true
      {
         ok = tailGate(tail)
         if ok {break}
         if count <= n {break}
         count &-= 1
         decCursor()
      }
      return restoreIndexes(ok, saveStart, saveEnd)
   }



   /**
   nTomSetC_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the SetC. Lazy evaluation
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC_lazy( cs, n:n, m:m ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   
//   public final func nTomSetC_lazy
//   (
//      _ cs           :SetC,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart        = cursor
//      let saveEnd          = endStr
//      var charCnt    :Int  = 0
//      var result     :Bool = true // Default if n==0
//
//      // Make sure we match at least
//      // n characters (done for both
//      // eager and lazy matching):
//      
//      if n > 0
//      {
//         repeat
//         {
//            result =
//                  cursor < endStr
//               && cs.contains( haystack[cursor] )
//               
//            if result
//            {
//               charCnt += 1
//               incCursor()
//            }
//
//         } while result && charCnt < n
//      } // endif
// 
//      
//      // If we fail to match at least n copies from the cset,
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
//      // Handle lazy matching here:
//      // If not consuming, then just see if we can match
//      // up to m copies of the string:
//
//      repeat
//      {
//         
//         // Match the pattern following nTomStr;
//         // If it fails, we need to try matching
//         // another string using nTomStr:
//
//         result = tailGate( tail )
//         if result
//         {
//            break
//         }
//        
//         // If the closure failed and has backtracked
//         // here, see if we can consume another string:
//         
//         if charCnt <= m
//         {
//            // Code can match up to m characters.
//
//             result =
//                  cursor < endStr
//               && cs.contains( haystack[cursor] )
//               
//            if !result {break}
//            charCnt += 1
//            incCursor()
//
//
//
//         } // endif charCnt
//      } while charCnt <= m
//      result = result && charCnt <= m
//      
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )   } // end nTomSetC
//

   public final func nTomSetC_lazy
   (
      _ cs   : SetC,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomSetC_lazy: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return cs.contains(haystack[cursor])
         }

      var count = 0

      // 1) Consume at least n characters
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Lazy: try tail first; if it fails,
      //    consume one more (up to m), then try again
      
      var ok = false
      while true
      {
         ok = tailGate(tail)
         if ok {break}

         // If we’ve reached m or can’t match another char, stop
         
         guard count < m, hit() else {break}

         incCursor()
         count &+= 1
      }

      ok = ok && count >= n && count <= m && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   /**
   nTomSetC_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the SetC. Does not consume matched chars.
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC_peek( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
//   @inline( __always )
//   public final func nTomSetC_peek
//   (
//      _ cs           :SetC,
//      n              :Int,
//      m              :Int,
//      _ tail         :PatClosure = {true}
//   )->Bool
//   {
//      var saveStart = cursor
//      
//         // Helper, to reset cursor:
//   
//         func tail2()->Bool
//         {
//            cursor = saveStart
//            let result = tail()
//           return result
//         }
//
//      return nTomSetC( cs, n:n, m:m, tail2 )
//   } // end nTomSetC_peek

   public final func nTomSetC_peek
   (
      _ cs   : SetC,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // m kept for symmetry with the consuming version; for peek we only verify ≥ n
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomSetC_peek: requires 0 ≤ n ≤ m")

      @inline(__always)
      func hit(at i: String.Index) -> Bool
      {
         guard i < endStr else
         {
            return false
         }
         return cs.contains(haystack[i])
      }

      // Look ahead without consuming to ensure at
      // least n matches are possible. No need to
      // check for m copies, matching n is good
      // enough for peek operation (with no capture).
      
      var i = cursor
      var count = 0
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Peek only; do not consume.
      // Tail runs from the current cursor.
      
      return tailGate(tail)
   }

  
   /**
   nTomSetC(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the SetC.
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline( __always )
   public final func nTomSetC
   (
      _ cs           :SetC,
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

      return nTomSetC( cs, n:n, m:m, tail2 )
   } // end nTomSetC
  
   /**
   nTomSetC_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the SetC. Lazy matching.
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline( __always )
   public final func nTomSetC_lazy
   (
      _ cs           :SetC,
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

      return nTomSetC_lazy( cs, n:n, m:m, tail2 )
   } // end nTomSetC_lazy

  
   
   /**
   nTomSetC_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the SetC. Does not consume matched chars.
   
   - parameter cs: SetC; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomSetC_peek( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   


   public final func nTomSetC_peek
   (
      _ cs        : SetC,
      n           : Int,
      m           : Int,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      // For peek: verify ≥ n are possible, then greedily extend up to m (no consumption)
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomSetC_peek (capture): require 0s ≤ n ≤ m")

         @inline(__always)
         func hit(at i: String.Index) -> Bool
         {
            guard i < endStr else
            {
               return false
            }
            return cs.contains(haystack[i])
         }

      let start = cursor
      var i = start
      var count = 0

      // Ensure at least n matches are possible
      
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Eagerly extend up to m (capturing, so must
      // include m copies):
      
      while count < m, hit(at: i)
      {
         i = haystack.index(after: i)
         count &+= 1
      }

      // Capture the would-be matched slice (could be empty if n == 0)
      if count == 0
      {
         capture.s = haystack[start..<start] // empty string
      }
      else
      {
         let last = haystack.index(before: i)
         capture.s = haystack[start...last]
      }

      // Peek only; do not consume. Tail runs from current cursor.
      
      return tailGate(tail)
   }



   //---------------------------------------------------
   
   /**
   zeroOrOneSetC(\_:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneSetC
   
   /**
   zeroOrOneSetC_lazy(\_:\_: )->Bool --
   Optionally matches a character from a character set. Lazy matching.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC_lazy
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneSetC_lazy
   
   
   /**
   zeroOrOneSetC_peek(\_:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched characters.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC_peek
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneSetC_peek
   
   
   /**
   zeroOrOneSetC(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneSetC
   
   /**
   zeroOrOneSetC_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Lazy matching.
   
   - parameter cs: SetC; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC_lazy
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneSetC_lazy
   
   /**
   zeroOrOneSetC_peek(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched characters.
   Captures matched characters.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneSetC_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneSetC_peek
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                 tail
             )
   } // end peekZeroOrOneSetC


   //-------------------------------------------------------------------------
   
      
   /**
   zeroOrMoreSetC\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set.
   
   - parameter cs: SetC; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreSetC
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreSetC
   
   /**
   zeroOrMoreSetC_lazy\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Lazy matching.
   
   - parameter cs: SetC; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreSetC_lazy
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreSetC_lazy
   
   
   /**
   zeroOrMoreSetC_peek\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: SetC; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   
   @inline( __always )
   public final func zeroOrMoreSetC_peek
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreSetC_peek
   
   /**
   zeroOrMoreSetC\_:capture:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Captures matched text.
   
   - parameter cs: SetC; The character setto match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreSetC
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreSetC
   
   /**
   zeroOrMoreSetC_lazy\_:capture:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Captures matched text.
   Lazy matching.
   
   - parameter cs: SetC; The character setto match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreSetC_lazy
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreSetC_lazy
   
   /**
   zeroOrMoreSetC_peek\_:capture:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: SetC; The character setto match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreSetC_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   
   @inline( __always )
   public final func zeroOrMoreSetC_peek
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreSetC_peek
   


   //-------------------------------------------------------------------------
   
   
   /**
   oneOrMoreSetC(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreASetC
   
   
   /**
   oneOrMoreSetC_lazy(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set. Lazy matching.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC_lazy( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC_lazy
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreASetC_lazy
   
   
   /**
   oneOrMoreSetC_peek(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomSetC_peek call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC_peek
   (
      _ cs           :SetC,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreSetC_peek
   
   /**
   oneOrMoreSetC(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from a character set. Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC( cs, capture:capture:  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreASetC
   
   /**
   oneOrMoreSetC_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from a character set. Lazy matching. Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC( cs, capture:capture:  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC_lazy
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreASetC_lazy
   
   /**
   oneOrMoreSetC_peek(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from a character set. Does not consume matched chars.
   Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreSetC_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomSetC_peek call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreSetC_peek
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreSetC_peek
         


   //-------------------------------------------------------------------------
   
   /**
   nSetC(\_:n:\_: )->Bool --
   Optionally matches n characters from a character set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nSetC( cs, n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   @inline( __always )
   public final func nSetC
   (
      _ cs           :SetC,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nSetC

   /**
   nSetC_peek(\_:n:\_: )->Bool --
   Optionally matches n characters from a character set. Does not consume matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nSetC_peek( cs, n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   @inline( __always )
   public final func nSetC_peek
   (
      _ cs           :SetC,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nSetC_peek

   
   /**
   nSetC(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from a character set. Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nSetC( cs, n:n , capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   @inline( __always )
   public final func nSetC
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nSetC
   
   /**
   nSetC_peek(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from a character set. Does not consume matched text.
   Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nSetC_peek( cs, n:n, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   @inline( __always )
   public final func nSetC_peek
   (
      _ cs           :SetC,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomSetC_peek(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nSetC_peek


   // ------------------------------------------------------------------------
   
   
   /**
   upToSetC(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from SetC are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToSetC cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToSetC
   (
      _ cs        :SetC,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if matched
      if result   // True if we matched.
      {
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToSetC

   
   /**
   upToSetC_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set. Does not consume matched text
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from SetC are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToSetC_peek( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToSetC_peek
   (
      _ cs        :SetC,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if matched
      if result   // True if we matched.
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToSetC_peek

    /**
   upToSetC(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set. Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from SetC are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToSetC( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToSetC
   (
      _ cs        :SetC,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if matched
      if result   // True if we matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToSetC
   
   /**
   upToSetC_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set. Does not consume matched text.
   Captures matched text
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from SetC are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToSetC_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToSetC_peek
   (
      _ cs        :SetC,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if matched
      if result   // True if we matched.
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
   }// end upToSetC_peek


   //----------------------------------------------------------------------
   
   /**
   thruSetC(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet cs  ){ additional pattern matching functions }
   */
   
   public final func thruSetC
   (
      _ cs:SetC,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruSetC
   
   
   /**
   thruSetC_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes no text..
   Fails if it cannot a character in the set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruSetC_peek( cs  ){ additional pattern matching functions }
   */
   
   public final func thruSetC_peek
   (
      _ cs:SetC,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruSetC_peek
   
   /**
   thruSetC(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: SetC; The character set to match against.
   - parameter capture: Substring; Receives matched text.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet( cs, capture:capture  ){ additional pattern matching functions }
   */
   
   public final func thruSetC
   (
      _ cs:SetC,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruSetC
       
   
   /**
   thruSetC_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes no text..
   Fails if it cannot a character in the set.
   
   - parameter cs: SetC; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruSetC_peek( cs, capture:capture  ){ additional pattern matching functions }
   */
   
   public final func thruSetC_peek
   (
      _ cs:SetC,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruSetC_peek
       


} // extension Pattern

//
//  Stack.swift
//  SPML

//--------------------------------------------
//
// Stack class
//
// A generic stack.

public struct Stack<T>
{
   private var theStack:Array<T>
   
   public init()
   {
      theStack = []
   }
   
   public init( reservedCapacity: Int )
   {
      theStack = []
      theStack.reserveCapacity( reservedCapacity )
   }
   
   var isEmpty:Bool
   {
      theStack.isEmpty
   }
   
   var count:Int
   {
      theStack.count
   }
   
   public mutating func push( _ value:T )
   {
      theStack.append( value )
   }
   
   // Stictly speaking, there is no
   // need to make pop's value optional.
   // The expression evaluation will
   // never pop more items than it pushes
   // (assuming no bugs in the code).
   
   public mutating func pop()->T?
   {
      let t = theStack.removeLast()
      return t
   }
   
   public func tos()->T?
   {
      guard theStack.startIndex < theStack.endIndex else { return nil }
      
      let t = theStack[ theStack.endIndex - 1]
      return t
   }

} // end struct Stack

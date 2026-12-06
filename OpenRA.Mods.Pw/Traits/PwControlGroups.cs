#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using System.Collections.Generic;
using System.Linq;
using OpenRA.Mods.Common.Traits;
using OpenRA.Traits;

namespace OpenRA.Mods.Pw.Traits
{
	internal static class PwSelection
	{
		public static bool CanCommand(Actor actor) =>
			actor.IsInWorld && !actor.IsDead && !actor.Disposed && actor.Owner == actor.World.LocalPlayer;

		public static bool IsCommandSelected(Actor actor) => CanCommand(actor) && actor.World.Selection.Contains(actor);
	}

	public class PwControlGroupsInfo : ControlGroupsInfo
	{
		public override object Create(ActorInitializer init) => new PwControlGroups(init.World, this);
	}

	public class PwControlGroups : ControlGroups, IControlGroups
	{
		readonly World world;

		public PwControlGroups(World world, PwControlGroupsInfo info)
			: base(world, info)
		{
			this.world = world;
		}

		// Filter recall and camera jumps even between the actor's lifetime change and the stock cleanup tick.
		// The stock group retains its passenger entries while they are out of the world.
		IEnumerable<Actor> Recallable(int group) => GetActorsInControlGroup(group).Where(PwSelection.CanCommand);

		IEnumerable<Actor> IControlGroups.GetActorsInControlGroup(int group) => Recallable(group);

		void IControlGroups.SelectControlGroup(int group) => world.Selection.Combine(world, Recallable(group), false, false);

		void IControlGroups.CombineSelectionWithControlGroup(int group) => world.Selection.Combine(world, Recallable(group), true, false);
	}
}

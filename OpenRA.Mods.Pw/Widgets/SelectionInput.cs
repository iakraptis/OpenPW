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

using System;
using OpenRA.Mods.Common.Widgets;

namespace OpenRA.Mods.Pw.Widgets
{
	static class SelectionInput
	{
		public static void Bind(ButtonWidget button, World world, Func<bool> isCurrent)
		{
			int? pressSelection = null;
			button.OnMouseDown = _ => pressSelection = isCurrent() ? world.Selection.Hash : null;
			button.OnMouseUp = _ =>
			{
				if (pressSelection == world.Selection.Hash && isCurrent())
					button.OnClick();

				pressSelection = null;
			};
			button.OnKeyPress = _ =>
			{
				if (isCurrent())
					button.OnClick();
			};
		}
	}
}
